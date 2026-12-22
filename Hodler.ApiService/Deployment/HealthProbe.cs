using System.Globalization;

namespace Hodler.ApiService.Deployment;

/// <summary>
/// <c>dotnet Hodler.ApiService.dll --healthcheck</c>: asks the running instance in the same
/// container for <c>/health</c> and exits 0 when it answers 2xx, 1 otherwise.
/// </summary>
/// <remarks>
/// The runtime image (<c>mcr.microsoft.com/dotnet/aspnet</c>) has no curl or wget, so compose
/// health checks in the app-store templates call the app itself instead:
/// <c>["CMD", "dotnet", "/app/Hodler.ApiService.dll", "--healthcheck"]</c>.
/// </remarks>
internal static class HealthProbe
{
    internal const string Argument = "--healthcheck";
    private const int DefaultPort = 8080;

    internal static bool IsRequested(string[] args) =>
        args.Any(argument => string.Equals(argument, Argument, StringComparison.OrdinalIgnoreCase));

    internal static async Task<int> RunAsync(Func<string, string?> read, HttpMessageHandler? handler = null)
    {
        var uri = new Uri($"http://127.0.0.1:{ResolvePort(read)}/health");

        try
        {
            using var client = handler is null ? new HttpClient() : new HttpClient(handler);
            client.Timeout = TimeSpan.FromSeconds(5);

            using var response = await client.GetAsync(uri);
            return response.IsSuccessStatusCode ? 0 : 1;
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException)
        {
            return 1;
        }
    }

    /// <summary>
    /// The port Kestrel listens on: an injected <c>PORT</c> wins (as in
    /// <see cref="DeploymentEnvironment"/>), then the first <c>ASPNETCORE_HTTP_PORTS</c> entry,
    /// then ASP.NET's container default 8080.
    /// </summary>
    internal static int ResolvePort(Func<string, string?> read)
    {
        foreach (var candidate in new[] { read("PORT"), read("ASPNETCORE_HTTP_PORTS")?.Split(';', ',')[0] })
        {
            if (int.TryParse(candidate?.Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var port)
                && port is > 0 and < 65536)
                return port;
        }

        return DefaultPort;
    }
}
