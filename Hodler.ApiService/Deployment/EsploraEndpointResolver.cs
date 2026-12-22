namespace Hodler.ApiService.Deployment;

/// <summary>
/// Chooses the Esplora-compatible REST API Hodler talks to. An explicitly configured URL that is
/// not the public default wins. Otherwise a local mempool/Esplora instance is probed first, and
/// the public mempool.space endpoint is used only when no local instance answers. Resolution
/// happens once at startup, so a failing provider is visible instead of silently falling back
/// between providers per request.
/// </summary>
public static class EsploraEndpointResolver
{
    public const string PublicDefault = "https://mempool.space/api";

    private static readonly string[] DefaultLocalUrls =
    [
        "http://mempool:3000/api",
        "http://mempool:8080/api",
        "http://mempool:8999/api",
        "http://mempool-api:3000/api",
        "http://mempool_api:3000/api",
        "http://esplora:3000/api",
        "http://localhost:3000/api",
        "http://127.0.0.1:3000/api",
    ];

    public static async Task<string> ResolveAsync(
        IConfiguration configuration,
        CancellationToken cancellationToken = default
    )
    {
        var bitcoinSection = configuration.GetSection("Bitcoin");
        var configured = bitcoinSection["EsploraUrl"];
        var autoDetect = bitcoinSection.GetValue("AutoDetectLocalEsplora", true);
        var localUrls = bitcoinSection.GetSection("LocalEsploraUrls").Get<string[]>();
        var candidates = localUrls is { Length: > 0 } ? localUrls : DefaultLocalUrls;

        return await ResolveAsync(
            configured,
            autoDetect,
            candidates,
            ProbeAsync,
            cancellationToken
        );
    }

    internal static async Task<string> ResolveAsync(
        string? configuredUrl,
        bool autoDetect,
        IReadOnlyCollection<string> localUrls,
        Func<string, CancellationToken, Task<bool>> probe,
        CancellationToken cancellationToken = default
    )
    {
        var configured = Normalize(configuredUrl);
        var publicDefault = PublicDefault.TrimEnd('/');

        // A custom URL is an explicit deployment decision and is never replaced by detection.
        if (configured is not null && !string.Equals(configured, publicDefault, StringComparison.OrdinalIgnoreCase))
            return configured;

        if (autoDetect && localUrls.Count > 0)
        {
            var checks = localUrls
                .Select(url => Normalize(url))
                .Where(url => url is not null)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .Select(async url =>
                {
                    try
                    {
                        return await probe(url!, cancellationToken) ? url : null;
                    }
                    catch (Exception) when (!cancellationToken.IsCancellationRequested)
                    {
                        return null;
                    }
                })
                .ToList();

            var results = await Task.WhenAll(checks);

            // Preserve candidate order so a local mempool wins over localhost when both answer.
            var local = results.FirstOrDefault(url => url is not null);

            if (local is not null)
                return local;
        }

        return configured ?? publicDefault;
    }

    private static async Task<bool> ProbeAsync(string baseUrl, CancellationToken cancellationToken)
    {
        using var client = new HttpClient { Timeout = TimeSpan.FromMilliseconds(750) };

        try
        {
            using var response = await client.GetAsync(
                $"{baseUrl}/blocks/tip/height",
                HttpCompletionOption.ResponseHeadersRead,
                cancellationToken
            );

            return response.IsSuccessStatusCode;
        }
        catch (Exception exception)
            when (exception is HttpRequestException or TaskCanceledException)
        {
            return false;
        }
    }

    private static string? Normalize(string? url) =>
        string.IsNullOrWhiteSpace(url) ? null : url.Trim().TrimEnd('/');
}
