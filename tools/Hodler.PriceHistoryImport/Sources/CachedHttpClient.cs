using System.Net;
using System.Security.Cryptography;
using System.Text;

namespace Hodler.PriceHistoryImport.Sources;

/// <summary>
/// Small HTTP client used by the one-off import tool: caches every successful response on disk so
/// re-runs never hit the free APIs twice, serialises requests to stay polite and retries
/// rate limits/transient failures with a real pause.
/// </summary>
internal sealed class CachedHttpClient : IDisposable
{
    private const int MaxAttempts = 5;
    private static readonly TimeSpan MinimumRequestInterval = TimeSpan.FromMilliseconds(350);

    private readonly string _cacheDirectory;
    private readonly HttpClient _httpClient;
    private readonly bool _useCache;
    private DateTimeOffset _lastRequestAt = DateTimeOffset.MinValue;

    public CachedHttpClient(string cacheDirectory, bool useCache)
    {
        _cacheDirectory = cacheDirectory;
        _useCache = useCache;
        _httpClient = new HttpClient
        {
            Timeout = TimeSpan.FromSeconds(90)
        };
        _httpClient.DefaultRequestHeaders.UserAgent.ParseAdd(
            "Hodler-PriceHistoryImport/1.0 (+https://github.com/upliftedrockband/Hodler)"
        );
        _httpClient.DefaultRequestHeaders.Accept.ParseAdd("application/json, text/csv, */*");
    }

    public async Task<string> GetStringAsync(string url, CancellationToken cancellationToken)
    {
        var cacheFile = CacheFile(url);

        if (_useCache && File.Exists(cacheFile))
            return await File.ReadAllTextAsync(cacheFile, cancellationToken);

        for (var attempt = 1; ; attempt++)
        {
            await ThrottleAsync(cancellationToken);

            using var response = await _httpClient.GetAsync(url, cancellationToken);

            if (response.IsSuccessStatusCode)
            {
                var body = await response.Content.ReadAsStringAsync(cancellationToken);

                if (_useCache)
                {
                    Directory.CreateDirectory(_cacheDirectory);
                    await File.WriteAllTextAsync(cacheFile, body, cancellationToken);
                }

                return body;
            }

            if (attempt >= MaxAttempts || !IsTransient(response.StatusCode))
                throw new HttpRequestException(
                    $"GET {url} failed with HTTP {(int)response.StatusCode} {response.ReasonPhrase}."
                );

            var delay = GetRetryDelay(response, attempt);
            Console.WriteLine(
                $"    HTTP {(int)response.StatusCode} from {new Uri(url).Host}; retrying in {delay.TotalSeconds:0}s (attempt {attempt}/{MaxAttempts})"
            );

            await Task.Delay(delay, cancellationToken);
        }
    }

    public void Dispose() => _httpClient.Dispose();

    private async Task ThrottleAsync(CancellationToken cancellationToken)
    {
        var elapsed = DateTimeOffset.UtcNow - _lastRequestAt;
        var wait = MinimumRequestInterval - elapsed;

        if (wait > TimeSpan.Zero)
            await Task.Delay(wait, cancellationToken);

        _lastRequestAt = DateTimeOffset.UtcNow;
    }

    private string CacheFile(string url)
    {
        var hash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(url)))[..40];

        return Path.Combine(_cacheDirectory, $"{hash}.cache");
    }

    private static bool IsTransient(HttpStatusCode statusCode) =>
        statusCode
            is HttpStatusCode.RequestTimeout
                or HttpStatusCode.TooManyRequests
                or HttpStatusCode.InternalServerError
                or HttpStatusCode.BadGateway
                or HttpStatusCode.ServiceUnavailable
                or HttpStatusCode.GatewayTimeout;

    private static TimeSpan GetRetryDelay(HttpResponseMessage response, int attempt)
    {
        var retryAfter = response.Headers.RetryAfter;

        if (retryAfter?.Delta is { } delta && delta > TimeSpan.Zero)
            return delta;

        if (retryAfter?.Date is { } date && date > DateTimeOffset.UtcNow)
            return date - DateTimeOffset.UtcNow;

        return TimeSpan.FromSeconds(Math.Pow(2, attempt + 1));
    }
}
