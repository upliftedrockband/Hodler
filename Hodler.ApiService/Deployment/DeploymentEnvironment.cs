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
    // The configuration keys intentionally contain no hyphen: /bin/sh (dash on
    // Debian) silently drops environment variables whose names are not valid
    // shell identifiers. The legacy keys are still read and written so existing
    // deployments keep working.
    internal const string DatabaseKey = "ConnectionStrings__" + ServiceConstants.DatabaseName;
    internal const string LegacyDatabaseKey = "ConnectionStrings__hodler-db";
    internal const string CacheKey = "ConnectionStrings__" + ServiceConstants.RedisCache;
    internal const string LegacyCacheKey = "ConnectionStrings__cache";

    private const string JwtSecretInfo = "Hodler.Jwt.SecretKey";
    private const int JwtSecretLength = 32;

    /// <summary>
    /// Friendly names used by the compose file, the README and the platform templates. They are
    /// mapped onto the configuration keys the application actually reads, but only when the real
    /// key is absent, so an explicitly configured value is never overwritten.
    /// </summary>
    private static readonly (string Alias, string ConfigurationKey)[] OptionalAliases =
    [
        ("JWT_SECRET_KEY", "Jwt__SecretKey"),
        ("JWT__SECRET_KEY", "Jwt__SecretKey"),
        ("API_KEY_ENCRYPTION_KEY", "ApiKeyEncryption__Key"),
        ("REGISTRATION_MODE", "Registration__Mode"),
        ("MARKET_FEEDS_ENABLED", "Market__ExternalFeedsEnabled"),
        ("HODLER_ADMIN_EMAIL", "Bootstrap__AdminEmail"),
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
    public static void Apply() =>
        Apply(Environment.GetEnvironmentVariable, Environment.SetEnvironmentVariable);

    internal static void Apply(Func<string, string?> read, Action<string, string?> write)
    {
        var database = NormalizeDatabaseConnection(read);
        var cache = NormalizeCacheConnection(read);

        ApplyPort(read, write);
        ApplyOptionalAliases(read, write);
        ApplyPersistedSecrets(read, write);

        if (!string.IsNullOrWhiteSpace(database))
        {
            write(DatabaseKey, database);
            write(LegacyDatabaseKey, database);
        }

        if (!string.IsNullOrWhiteSpace(cache))
        {
            write(CacheKey, cache);
            write(LegacyCacheKey, cache);
        }
    }

    internal static string? NormalizeDatabaseConnection(Func<string, string?> read)
    {
        var configured = FirstNonEmpty(
            read(DatabaseKey),
            read(LegacyDatabaseKey)
        );

        if (!string.IsNullOrWhiteSpace(configured))
            return configured.Contains('=')
                ? configured
                : NormalizePostgresUrl(configured);

        var url = FirstNonEmpty(
            read("DATABASE_URL"),
            read("POSTGRES_URL"),
            read("DATABASE_CONNECTION_STRING")
        );

        if (!string.IsNullOrWhiteSpace(url))
            return NormalizePostgresUrl(url);

        var host = FirstNonEmpty(
            read("POSTGRES_HOST"),
            read("PGHOST")
        );

        if (string.IsNullOrWhiteSpace(host))
            return null;

        var port = FirstNonEmpty(
            read("POSTGRES_PORT"),
            read("PGPORT"),
            "5432"
        );

        var user = FirstNonEmpty(
            read("POSTGRES_USER"),
            read("POSTGRES_USERNAME"),
            read("PGUSER"),
            "postgres"
        );

        var password = FirstNonEmpty(
            read("POSTGRES_PASSWORD"),
            read("PGPASSWORD")
        );

        var database = FirstNonEmpty(
            read("POSTGRES_DB"),
            read("POSTGRES_DATABASE"),
            read("PGDATABASE"),
            "hodler-db"
        );

        var builder = new StringBuilder()
            .Append("Host=").Append(host)
            .Append(";Port=").Append(port)
            .Append(";Username=").Append(user)
            .Append(";Database=").Append(database);

        if (!string.IsNullOrWhiteSpace(password))
            builder.Append(";Password=").Append(password);

        var sslMode = read("POSTGRES_SSLMODE") ?? read("PGSSLMODE");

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

    internal static string? NormalizeCacheConnection(Func<string, string?> read)
    {
        var configured = FirstNonEmpty(
            read(CacheKey),
            read(LegacyCacheKey)
        );

        if (!string.IsNullOrWhiteSpace(configured))
            return IsCacheUrl(configured) ? NormalizeRedisUrl(configured) : configured;

        var url = FirstNonEmpty(
            read("REDIS_URL"),
            read("CACHE_URL"),
            read("CACHE_CONNECTION_STRING")
        );

        if (!string.IsNullOrWhiteSpace(url))
            return NormalizeRedisUrl(url);

        var host = FirstNonEmpty(
            read("CACHE_HOST"),
            read("REDIS_HOST")
        );

        if (string.IsNullOrWhiteSpace(host))
            return null;

        var port = FirstNonEmpty(
            read("CACHE_PORT"),
            read("REDIS_PORT"),
            "6379"
        );

        var builder = new StringBuilder()
            .Append(host).Append(':').Append(port)
            .Append(",abortConnect=false");

        var password = FirstNonEmpty(
            read("CACHE_PASSWORD"),
            read("REDIS_PASSWORD")
        );

        if (!string.IsNullOrWhiteSpace(password))
            builder.Append(",password=").Append(password);

        var user = FirstNonEmpty(
            read("CACHE_USER"),
            read("REDIS_USER")
        );

        if (!string.IsNullOrWhiteSpace(user) && user != "default")
            builder.Append(",user=").Append(user);

        if (IsTrue(read("CACHE_SSL")) || IsTrue(read("REDIS_SSL")))
            builder.Append(",ssl=true");

        var database = FirstNonEmpty(
            read("CACHE_DATABASE"),
            read("REDIS_DATABASE")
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

    private static void ApplyPort(Func<string, string?> read, Action<string, string?> write)
    {
        var port = read("PORT");

        if (string.IsNullOrWhiteSpace(port)
            || !int.TryParse(port, NumberStyles.Integer, CultureInfo.InvariantCulture, out _))
            return;

        // An explicit ASPNETCORE_URLS endpoint always wins. Otherwise PORT wins over
        // ASPNETCORE_HTTP_PORTS because managed platforms (Render, Railway, DigitalOcean)
        // route to the PORT they inject, while the image itself defaults to 5469.
        if (string.IsNullOrWhiteSpace(read("ASPNETCORE_URLS")))
            write("ASPNETCORE_HTTP_PORTS", port);
    }

    private static void ApplyOptionalAliases(Func<string, string?> read, Action<string, string?> write)
    {
        foreach (var (alias, configurationKey) in OptionalAliases)
        {
            if (!string.IsNullOrWhiteSpace(read(configurationKey)))
                continue;

            var value = read(alias);

            if (!string.IsNullOrWhiteSpace(value))
                write(configurationKey, value);
        }
    }

    /// <summary>
    /// When <c>HODLER_SECRETS_DIR</c> (or <c>Secrets__Directory</c>) is set, fills each missing
    /// signing/encryption secret from a random value kept in that directory. Explicit secrets
    /// always win and are never written to disk.
    /// </summary>
    private static void ApplyPersistedSecrets(Func<string, string?> read, Action<string, string?> write)
    {
        var directory = FirstNonEmpty(read("Secrets__Directory"), read("HODLER_SECRETS_DIR"));

        if (string.IsNullOrWhiteSpace(directory))
            return;

        if (string.IsNullOrWhiteSpace(read("Jwt__SecretKey")))
            write("Jwt__SecretKey", PersistedSecrets.LoadOrCreate(directory, PersistedSecrets.JwtSecretFileName));

        if (string.IsNullOrWhiteSpace(read("ApiKeyEncryption__Key")))
            write(
                "ApiKeyEncryption__Key",
                PersistedSecrets.LoadOrCreate(directory, PersistedSecrets.ApiKeyEncryptionFileName)
            );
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
