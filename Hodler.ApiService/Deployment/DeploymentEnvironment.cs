using System.Globalization;
using System.Security.Cryptography;
using System.Text;

namespace Hodler.ApiService.Deployment;

/// <summary>
/// Translates the connection strings and secrets that managed platforms inject into the
/// configuration keys the application reads. This runs before <see cref="WebApplication"/>
/// is created so every provider (commands, queries and the startup initializer) sees the
/// normalized values and no platform-specific code leaks into the rest of the app.
/// </summary>
public static class DeploymentEnvironment
{
    private const string DatabaseKey = "ConnectionStrings__hodler-db";
    private const string CacheKey = "ConnectionStrings__cache";
    private const string JwtSecretKey = "Jwt__SecretKey";

    private const string JwtSecretInfo = "Hodler.Jwt.SecretKey";
    private const int JwtSecretLength = 32;

    /// <summary>
    /// Friendly names used by the compose file, the README and the platform templates. They are
    /// mapped onto the configuration keys the application actually reads, but only when the real
    /// key is absent, so an explicitly configured value is never overwritten.
    /// </summary>
    private static readonly (string Alias, string ConfigurationKey)[] OptionalAliases =
    [
        ("COIN_DESK_API_KEY", "ExternalApis__CoinDesk__ApiKey"),
        ("API_KEY_ENCRYPTION_KEY", "ApiKeyEncryption__Key"),
        ("BITCOIN_PRICES_SEED_ENABLED", "Bitcoin__PricesSeed__Enabled"),
        ("BITCOIN_BLOCKSTREAM_URL", "Bitcoin__BlockstreamUrl"),
        ("BITCOIN_MAX_TRANSACTIONS_PER_ADDRESS", "Bitcoin__MaxTransactionsPerAddress"),
        ("BITCOIN_PAGE_REQUEST_INTERVAL_MS", "Bitcoin__PageRequestIntervalMilliseconds")
    ];

    /// <summary>
    /// Reads the platform-provided variables, normalizes them and writes the result back as
    /// environment variables. Existing explicit configuration always wins, so self-hosted
    /// deployments keep behaving exactly as before.
    /// </summary>
    public static void Apply()
    {
        var database = NormalizeDatabaseConnection();
        var cache = NormalizeCacheConnection();

        ApplyPort();
        ApplyOptionalAliases();

        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable(JwtSecretKey)))
        {
            var explicitSecret = FirstNonEmpty(
                Environment.GetEnvironmentVariable("JWT_SECRET_KEY"),
                Environment.GetEnvironmentVariable("JWT__SECRET_KEY")
            );

            // A managed platform that cannot generate a secret still needs a stable signing key.
            // Deriving one from the database credential keeps sessions valid across restarts while
            // never shipping a default secret in the image. Rotating the database password
            // invalidates existing sessions, which is the expected trade-off for a zero-config
            // deployment.
            var secret = explicitSecret ?? DeriveJwtSecret(database);

            if (explicitSecret is null && !string.IsNullOrWhiteSpace(secret))
                Console.Error.WriteLine(
                    "JWT_SECRET_KEY is not set; deriving the JWT signing key and the exchange-credential key "
                    + "from the database connection. Set JWT_SECRET_KEY or API_KEY_ENCRYPTION_KEY to keep them "
                    + "stable when the database credential changes."
                );

            if (!string.IsNullOrWhiteSpace(secret))
                Environment.SetEnvironmentVariable(JwtSecretKey, secret);
        }

        if (!string.IsNullOrWhiteSpace(database))
            Environment.SetEnvironmentVariable(DatabaseKey, database);

        if (!string.IsNullOrWhiteSpace(cache))
            Environment.SetEnvironmentVariable(CacheKey, cache);
    }

    private static string? NormalizeDatabaseConnection()
    {
        var configured = Environment.GetEnvironmentVariable(DatabaseKey);

        if (!string.IsNullOrWhiteSpace(configured))
            return configured.Contains('=')
                ? configured
                : NormalizePostgresUrl(configured);

        var url = FirstNonEmpty(
            Environment.GetEnvironmentVariable("DATABASE_URL"),
            Environment.GetEnvironmentVariable("POSTGRES_URL"),
            Environment.GetEnvironmentVariable("DATABASE_CONNECTION_STRING")
        );

        if (!string.IsNullOrWhiteSpace(url))
            return NormalizePostgresUrl(url);

        var host = FirstNonEmpty(
            Environment.GetEnvironmentVariable("POSTGRES_HOST"),
            Environment.GetEnvironmentVariable("PGHOST")
        );

        if (string.IsNullOrWhiteSpace(host))
            return null;

        var port = FirstNonEmpty(
            Environment.GetEnvironmentVariable("POSTGRES_PORT"),
            Environment.GetEnvironmentVariable("PGPORT"),
            "5432"
        );

        var user = FirstNonEmpty(
            Environment.GetEnvironmentVariable("POSTGRES_USER"),
            Environment.GetEnvironmentVariable("POSTGRES_USERNAME"),
            Environment.GetEnvironmentVariable("PGUSER"),
            "postgres"
        );

        var password = FirstNonEmpty(
            Environment.GetEnvironmentVariable("POSTGRES_PASSWORD"),
            Environment.GetEnvironmentVariable("PGPASSWORD")
        );

        var database = FirstNonEmpty(
            Environment.GetEnvironmentVariable("POSTGRES_DB"),
            Environment.GetEnvironmentVariable("POSTGRES_DATABASE"),
            Environment.GetEnvironmentVariable("PGDATABASE"),
            "hodler-db"
        );

        var builder = new StringBuilder()
            .Append("Host=").Append(host)
            .Append(";Port=").Append(port)
            .Append(";Username=").Append(user)
            .Append(";Database=").Append(database);

        if (!string.IsNullOrWhiteSpace(password))
            builder.Append(";Password=").Append(password);

        var sslMode = Environment.GetEnvironmentVariable("POSTGRES_SSLMODE")
                      ?? Environment.GetEnvironmentVariable("PGSSLMODE");

        if (!string.IsNullOrWhiteSpace(sslMode))
            builder.Append(";SSL Mode=").Append(sslMode);

        return builder.ToString();
    }

    internal static string NormalizePostgresUrl(string value)
    {
        if (!Uri.TryCreate(value, UriKind.Absolute, out var uri))
            return value;

        if (uri.Scheme is not ("postgres" or "postgresql"))
            return value;

        var builder = new StringBuilder()
            .Append("Host=").Append(uri.Host)
            .Append(";Port=").Append(uri.IsDefaultPort ? 5432 : uri.Port);

        var userInfo = uri.UserInfo.Split(':', 2);

        builder.Append(";Username=").Append(Uri.UnescapeDataString(userInfo[0]));

        if (userInfo.Length > 1 && !string.IsNullOrEmpty(userInfo[1]))
            builder.Append(";Password=").Append(Uri.UnescapeDataString(userInfo[1]));

        var database = uri.AbsolutePath.Trim('/');

        if (!string.IsNullOrWhiteSpace(database))
            builder.Append(";Database=").Append(Uri.UnescapeDataString(database));

        AppendPostgresQueryOptions(builder, uri.Query);

        return builder.ToString();
    }

    private static void AppendPostgresQueryOptions(StringBuilder builder, string query)
    {
        if (string.IsNullOrWhiteSpace(query))
            return;

        foreach (var pair in query.TrimStart('?').Split('&', StringSplitOptions.RemoveEmptyEntries))
        {
            var parts = pair.Split('=', 2);
            var key = Uri.UnescapeDataString(parts[0]).ToLowerInvariant();
            var value = parts.Length > 1 ? Uri.UnescapeDataString(parts[1]) : string.Empty;

            switch (key)
            {
                case "sslmode":
                    builder.Append(";SSL Mode=").Append(value);
                    break;
                case "sslcert":
                    builder.Append(";SSL Certificate=").Append(value);
                    break;
                case "sslkey":
                    builder.Append(";SSL Key=").Append(value);
                    break;
                case "sslrootcert":
                    builder.Append(";Root Certificate=").Append(value);
                    break;
                case "trustservercertificate":
                    builder.Append(";Trust Server Certificate=").Append(value);
                    break;
                case "application_name":
                case "applicationname":
                    builder.Append(";Application Name=").Append(value);
                    break;
                case "connect_timeout":
                case "connecttimeout":
                    builder.Append(";Timeout=").Append(value);
                    break;
            }
        }
    }

    private static string? NormalizeCacheConnection()
    {
        var configured = Environment.GetEnvironmentVariable(CacheKey);

        if (!string.IsNullOrWhiteSpace(configured))
            return IsCacheUrl(configured) ? NormalizeRedisUrl(configured) : configured;

        var url = FirstNonEmpty(
            Environment.GetEnvironmentVariable("REDIS_URL"),
            Environment.GetEnvironmentVariable("CACHE_URL"),
            Environment.GetEnvironmentVariable("CACHE_CONNECTION_STRING")
        );

        if (!string.IsNullOrWhiteSpace(url))
            return NormalizeRedisUrl(url);

        var host = FirstNonEmpty(
            Environment.GetEnvironmentVariable("CACHE_HOST"),
            Environment.GetEnvironmentVariable("REDIS_HOST")
        );

        if (string.IsNullOrWhiteSpace(host))
            return null;

        var port = FirstNonEmpty(
            Environment.GetEnvironmentVariable("CACHE_PORT"),
            Environment.GetEnvironmentVariable("REDIS_PORT"),
            "6379"
        );

        var builder = new StringBuilder()
            .Append(host).Append(':').Append(port)
            .Append(",abortConnect=false");

        var password = FirstNonEmpty(
            Environment.GetEnvironmentVariable("CACHE_PASSWORD"),
            Environment.GetEnvironmentVariable("REDIS_PASSWORD")
        );

        if (!string.IsNullOrWhiteSpace(password))
            builder.Append(",password=").Append(password);

        var user = FirstNonEmpty(
            Environment.GetEnvironmentVariable("CACHE_USER"),
            Environment.GetEnvironmentVariable("REDIS_USER")
        );

        if (!string.IsNullOrWhiteSpace(user) && user != "default")
            builder.Append(",user=").Append(user);

        if (IsTrue(Environment.GetEnvironmentVariable("CACHE_SSL"))
            || IsTrue(Environment.GetEnvironmentVariable("REDIS_SSL")))
            builder.Append(",ssl=true");

        var database = FirstNonEmpty(
            Environment.GetEnvironmentVariable("CACHE_DATABASE"),
            Environment.GetEnvironmentVariable("REDIS_DATABASE")
        );

        if (!string.IsNullOrWhiteSpace(database))
            builder.Append(",defaultDatabase=").Append(database);

        return builder.ToString();
    }

    private static bool IsCacheUrl(string value) =>
        value.StartsWith("redis://", StringComparison.OrdinalIgnoreCase)
        || value.StartsWith("rediss://", StringComparison.OrdinalIgnoreCase);

    internal static string NormalizeRedisUrl(string value)
    {
        if (!IsCacheUrl(value) || !Uri.TryCreate(value, UriKind.Absolute, out var uri))
            return value;

        var builder = new StringBuilder()
            .Append(uri.Host).Append(':').Append(uri.IsDefaultPort ? 6379 : uri.Port);

        var userInfo = uri.UserInfo.Split(':', 2);

        if (userInfo.Length > 1 && !string.IsNullOrEmpty(userInfo[1]))
        {
            builder.Append(",password=").Append(Uri.UnescapeDataString(userInfo[1]));

            if (!string.IsNullOrWhiteSpace(userInfo[0]) && userInfo[0] != "default")
                builder.Append(",user=").Append(Uri.UnescapeDataString(userInfo[0]));
        }
        else if (userInfo.Length == 1 && !string.IsNullOrWhiteSpace(userInfo[0])
                 && userInfo[0] != "default")
        {
            // A single user-info component is either a bare password or a username. Managed
            // providers use the `user:password` form, so treat a lone value as a password.
            builder.Append(",password=").Append(Uri.UnescapeDataString(userInfo[0]));
        }

        if (uri.Scheme.Equals("rediss", StringComparison.OrdinalIgnoreCase))
            builder.Append(",ssl=true");

        builder.Append(",abortConnect=false");

        var database = uri.AbsolutePath.Trim('/');

        if (int.TryParse(database, NumberStyles.Integer, CultureInfo.InvariantCulture, out var index))
            builder.Append(",defaultDatabase=").Append(index);

        return builder.ToString();
    }

    private static void ApplyPort()
    {
        var port = Environment.GetEnvironmentVariable("PORT");

        if (string.IsNullOrWhiteSpace(port)
            || !int.TryParse(port, NumberStyles.Integer, CultureInfo.InvariantCulture, out _))
            return;

        // An explicit ASPNETCORE_URLS endpoint always wins. Otherwise PORT wins over
        // ASPNETCORE_HTTP_PORTS because the .NET base image already sets that variable to
        // 8080; managed platforms (Render, Railway, DigitalOcean) route to the PORT they inject.
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("ASPNETCORE_URLS")))
            Environment.SetEnvironmentVariable("ASPNETCORE_HTTP_PORTS", port);
    }

    private static void ApplyOptionalAliases()
    {
        foreach (var (alias, configurationKey) in OptionalAliases)
        {
            if (!string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable(configurationKey)))
                continue;

            var value = Environment.GetEnvironmentVariable(alias);

            if (!string.IsNullOrWhiteSpace(value))
                Environment.SetEnvironmentVariable(configurationKey, value);
        }
    }

    internal static string? DeriveJwtSecret(string? databaseConnection)
    {
        if (string.IsNullOrWhiteSpace(databaseConnection))
            return null;

        // The connection string contains the password but also host and database names, so the
        // derived key changes if any part of the deployment credential changes.
        var material = Encoding.UTF8.GetBytes(databaseConnection);

        return Convert.ToBase64String(
            HKDF.DeriveKey(
                HashAlgorithmName.SHA256,
                material,
                JwtSecretLength,
                salt: null,
                info: Encoding.UTF8.GetBytes(JwtSecretInfo)
            )
        );
    }

    private static bool IsTrue(string? value) =>
        bool.TryParse(value, out var result) && result;

    private static string? FirstNonEmpty(params string?[] values) =>
        values.FirstOrDefault(value => !string.IsNullOrWhiteSpace(value));
}
