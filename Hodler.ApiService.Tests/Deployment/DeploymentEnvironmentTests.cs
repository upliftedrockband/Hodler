using Hodler.ApiService.Deployment;

namespace Hodler.ApiService.Tests.Deployment;

public class DeploymentEnvironmentTests
{
    [Fact]
    public void NormalizePostgresUrl_ConvertsUrlAndQueryOptions()
    {
        var result = DeploymentEnvironment.NormalizePostgresUrl(
            "postgresql://hodler:p%40ss%3Aword@db.example.com:5433/hodler?sslmode=require&application_name=hodler"
        );

        Assert.Contains("Host=db.example.com", result);
        Assert.Contains("Port=5433", result);
        Assert.Contains("Username=hodler", result);
        Assert.Contains("Password=p@ss:word", result);
        Assert.Contains("Database=hodler", result);
        Assert.Contains("SSL Mode=require", result);
        Assert.Contains("Application Name=hodler", result);
    }

    [Fact]
    public void NormalizePostgresUrl_LeavesAnExistingNpgsqlStringAlone()
    {
        const string connection = "Host=localhost;Port=5432;Username=postgres;Database=hodler-db";

        Assert.Equal(connection, DeploymentEnvironment.NormalizePostgresUrl(connection));
    }

    [Fact]
    public void NormalizeRedisUrl_ConvertsTlsAndDatabase()
    {
        var result = DeploymentEnvironment.NormalizeRedisUrl(
            "rediss://default:p%3Ass%40word@cache.example.com:6380/2"
        );

        Assert.Equal(
            "cache.example.com:6380,password=p:ss@word,ssl=true,abortConnect=false,defaultDatabase=2",
            result
        );
    }

    [Fact]
    public void DeriveJwtSecret_IsStableAndAtLeast32Bytes()
    {
        const string database = "Host=db;Username=hodler;Password=secret;Database=hodler";

        var first = DeploymentEnvironment.DeriveJwtSecret(database);
        var second = DeploymentEnvironment.DeriveJwtSecret(database);
        var other = DeploymentEnvironment.DeriveJwtSecret(database + ";Port=5432");

        Assert.NotNull(first);
        Assert.Equal(first, second);
        Assert.NotEqual(first, other);
        Assert.True(Convert.FromBase64String(first!).Length >= 32);
    }

    [Fact]
    public void DeriveJwtSecret_ReturnsNullWithoutADatabaseConnection()
    {
        Assert.Null(DeploymentEnvironment.DeriveJwtSecret(null));
        Assert.Null(DeploymentEnvironment.DeriveJwtSecret("  "));
    }

    [Fact]
    public void ConfigurationKeys_AreShellSafe()
    {
        Assert.DoesNotContain('-', ServiceConstants.DatabaseName);
        Assert.DoesNotContain('-', ServiceConstants.RedisCache);
        Assert.DoesNotContain('-', DeploymentEnvironment.DatabaseKey);
        Assert.DoesNotContain('-', DeploymentEnvironment.CacheKey);
    }

    [Fact]
    public void Apply_PrefersTheSafeDatabaseKeyAndMirrorsItToTheLegacyKey()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["ConnectionStrings__HodlerDb"] = "Host=safe;Database=hodler",
            ["ConnectionStrings__hodler-db"] = "Host=legacy;Database=hodler"
        };

        Apply(environment);

        Assert.Equal("Host=safe;Database=hodler", environment["ConnectionStrings__HodlerDb"]);
        Assert.Equal("Host=safe;Database=hodler", environment["ConnectionStrings__hodler-db"]);
    }

    [Fact]
    public void Apply_HonorsTheLegacyHyphenatedDatabaseKey()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["ConnectionStrings__hodler-db"] = "Host=legacy;Database=hodler"
        };

        Apply(environment);

        Assert.Equal("Host=legacy;Database=hodler", environment["ConnectionStrings__HodlerDb"]);
        Assert.Equal("Host=legacy;Database=hodler", environment["ConnectionStrings__hodler-db"]);
    }

    [Fact]
    public void Apply_BuildsTheDatabaseConnectionFromPostgresVariables()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["POSTGRES_HOST"] = "db.internal",
            ["POSTGRES_PORT"] = "6543",
            ["POSTGRES_USER"] = "alice",
            ["POSTGRES_PASSWORD"] = "s3cret",
            ["POSTGRES_DB"] = "portfolio"
        };

        Apply(environment);

        const string expected =
            "Host=db.internal;Port=6543;Username=alice;Database=portfolio;Password=s3cret";

        Assert.Equal(expected, environment["ConnectionStrings__HodlerDb"]);
        Assert.Equal(expected, environment["ConnectionStrings__hodler-db"]);
    }

    [Fact]
    public void Apply_PrefersTheDatabaseUrlOverPostgresVariables()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["DATABASE_URL"] = "postgres://bob:p%40ss@db.example.com:5433/hodler",
            ["POSTGRES_HOST"] = "ignored",
            ["POSTGRES_DB"] = "ignored"
        };

        Apply(environment);

        const string expected =
            "Host=db.example.com;Port=5433;Username=bob;Password=p@ss;Database=hodler";

        Assert.Equal(expected, environment["ConnectionStrings__HodlerDb"]);
        Assert.Equal(expected, environment["ConnectionStrings__hodler-db"]);
    }

    [Fact]
    public void Apply_PrefersTheSafeCacheKeyAndMirrorsItToTheLegacyKey()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["ConnectionStrings__HodlerCache"] = "redis://:safe@cache:6380/1",
            ["ConnectionStrings__cache"] = "legacy:6379"
        };

        Apply(environment);

        const string expected =
            "cache:6380,password=safe,abortConnect=false,defaultDatabase=1";

        Assert.Equal(expected, environment["ConnectionStrings__HodlerCache"]);
        Assert.Equal(expected, environment["ConnectionStrings__cache"]);
    }

    [Fact]
    public void Apply_HonorsTheLegacyCacheKey()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["ConnectionStrings__cache"] = "cache:6379,password=legacy"
        };

        Apply(environment);

        Assert.Equal("cache:6379,password=legacy", environment["ConnectionStrings__HodlerCache"]);
        Assert.Equal("cache:6379,password=legacy", environment["ConnectionStrings__cache"]);
    }

    [Fact]
    public void Apply_MapsTheEsploraUrlAlias()
    {
        var environment = new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["BITCOIN_ESPLORA_URL"] = "https://mempool.space/api"
        };

        Apply(environment);

        Assert.Equal("https://mempool.space/api", environment["Bitcoin__EsploraUrl"]);
    }

    private static void Apply(Dictionary<string, string?> environment)
    {
        DeploymentEnvironment.Apply(
            key => environment.TryGetValue(key, out var value) ? value : null,
            (key, value) => environment[key] = value
        );
    }
}
