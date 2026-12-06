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
}
