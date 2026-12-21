using Hodler.ApiService.Deployment;

namespace Hodler.ApiService.Tests.Deployment;

public sealed class PersistedSecretsTests : IDisposable
{
    private readonly string _directory = Path.Combine(
        Path.GetTempPath(),
        "hodler-secrets-" + Guid.NewGuid().ToString("N")
    );

    public void Dispose()
    {
        if (Directory.Exists(_directory))
            Directory.Delete(_directory, recursive: true);
    }

    private (Dictionary<string, string?> Environment, Func<string, string?> Read, Action<string, string?> Write)
        EnvironmentWith(params (string Key, string Value)[] values)
    {
        var environment = values.ToDictionary(value => value.Key, value => (string?)value.Value);
        return (environment, key => environment.GetValueOrDefault(key), (key, value) => environment[key] = value);
    }

    [Fact]
    public void Apply_CreatesBothSecretsOnceAndReusesThem()
    {
        var first = EnvironmentWith(("HODLER_SECRETS_DIR", _directory));
        DeploymentEnvironment.Apply(first.Read, first.Write);

        var jwt = first.Environment["Jwt__SecretKey"];
        var encryption = first.Environment["ApiKeyEncryption__Key"];

        Assert.False(string.IsNullOrWhiteSpace(jwt));
        Assert.False(string.IsNullOrWhiteSpace(encryption));
        Assert.True(jwt!.Length >= 32);
        Assert.NotEqual(jwt, encryption);

        var restart = EnvironmentWith(("HODLER_SECRETS_DIR", _directory));
        DeploymentEnvironment.Apply(restart.Read, restart.Write);

        Assert.Equal(jwt, restart.Environment["Jwt__SecretKey"]);
        Assert.Equal(encryption, restart.Environment["ApiKeyEncryption__Key"]);
    }

    [Fact]
    public void Apply_NeverReplacesAnExplicitSecret()
    {
        var explicitSecret = new string('x', 40);
        var env = EnvironmentWith(("HODLER_SECRETS_DIR", _directory), ("JWT_SECRET_KEY", explicitSecret));

        DeploymentEnvironment.Apply(env.Read, env.Write);

        Assert.Equal(explicitSecret, env.Environment["Jwt__SecretKey"]);
        Assert.False(File.Exists(Path.Combine(_directory, PersistedSecrets.JwtSecretFileName)));
        Assert.True(File.Exists(Path.Combine(_directory, PersistedSecrets.ApiKeyEncryptionFileName)));
    }

    [Fact]
    public void Apply_DoesNothingWithoutADirectory()
    {
        var env = EnvironmentWith();

        DeploymentEnvironment.Apply(env.Read, env.Write);

        Assert.False(env.Environment.ContainsKey("Jwt__SecretKey"));
        Assert.False(env.Environment.ContainsKey("ApiKeyEncryption__Key"));
    }

    [Fact]
    public void LoadOrCreate_RestrictsTheFileToTheOwner()
    {
        if (OperatingSystem.IsWindows())
            return;

        PersistedSecrets.LoadOrCreate(_directory, PersistedSecrets.JwtSecretFileName);

        var mode = File.GetUnixFileMode(Path.Combine(_directory, PersistedSecrets.JwtSecretFileName));
        Assert.Equal(UnixFileMode.UserRead | UnixFileMode.UserWrite, mode);
    }

    [Fact]
    public void LoadOrCreate_RejectsATruncatedSecret()
    {
        Directory.CreateDirectory(_directory);
        File.WriteAllText(Path.Combine(_directory, PersistedSecrets.JwtSecretFileName), "short");

        Assert.Throws<InvalidOperationException>(
            () => PersistedSecrets.LoadOrCreate(_directory, PersistedSecrets.JwtSecretFileName)
        );
    }

    [Fact]
    public void LoadOrCreate_FailsClosedWhenTheDirectoryCannotBeCreated()
    {
        // A file where the directory should be makes Directory.CreateDirectory fail.
        Directory.CreateDirectory(_directory);
        var blocked = Path.Combine(_directory, "not-a-directory");
        File.WriteAllText(blocked, "x");

        Assert.Throws<InvalidOperationException>(
            () => PersistedSecrets.LoadOrCreate(blocked, PersistedSecrets.JwtSecretFileName)
        );
    }

    [Fact]
    public void Apply_MapsTheRegistrationAndMarketFeedAliases()
    {
        var env = EnvironmentWith(("REGISTRATION_MODE", "FirstUserOnly"), ("MARKET_FEEDS_ENABLED", "false"));

        DeploymentEnvironment.Apply(env.Read, env.Write);

        Assert.Equal("FirstUserOnly", env.Environment["Registration__Mode"]);
        Assert.Equal("false", env.Environment["Market__ExternalFeedsEnabled"]);
    }
}
