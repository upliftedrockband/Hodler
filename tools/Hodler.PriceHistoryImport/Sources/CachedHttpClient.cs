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
    private static readonly TimeSpan DefaultRequestTimeout = TimeSpan.FromSeconds(30);

    private readonly string _cacheDirectory;
    private readonly HttpClient _httpClient;
    private readonly bool _useCache;
    private readonly TimeSpan _requestTimeout;
    private readonly Func<int, TimeSpan> _retryDelay;
    private DateTimeOffset _lastRequestAt = DateTimeOffset.MinValue;

    public CachedHttpClient(
        string cacheDirectory,
        bool useCache,
        HttpMessageHandler? handler = null,
        TimeSpan? requestTimeout = null,
        Func<int, TimeSpan>? retryDelay = null
    )
    {
        _cacheDirectory = cacheDirectory;
        _useCache = useCache;
        _requestTimeout = requestTimeout ?? DefaultRequestTimeout;
        _retryDelay = retryDelay ?? DefaultRetryDelay;
        _httpClient = new HttpClient(handler ?? new HttpClientHandler(), disposeHandler: true)
        {
            // Each attempt has its own timeout so a slow response can be retried instead of
            // aborting the whole refresh.
            Timeout = Timeout.InfiniteTimeSpan,
        };
        _httpClient.DefaultRequestHeaders.UserAgent.ParseAdd(
            "Hodler-PriceHistoryImport/1.0 (+https://github.com/upliftedrockband/Hodler)"
        );
        _httpClient.DefaultRequestHeaders.Accept.ParseAdd("application/json, text/csv, */*");
    }

    public async Task<string> GetStringAsync(string url, CancellationToken cancellationToken)
    {
        var bytes = await GetBytesAsync(url, cancellationToken);
        return Encoding.UTF8.GetString(bytes);
    }

    public async Task<byte[]> GetBytesAsync(string url, CancellationToken cancellationToken)
    {
        var cacheFile = CacheFile(url);
        var host = new Uri(url).Host;

        if (_useCache && File.Exists(cacheFile))
            return await File.ReadAllBytesAsync(cacheFile, cancellationToken);

        for (var attempt = 1; ; attempt++)
        {
            await ThrottleAsync(cancellationToken);

            using var attemptCancellation = CancellationTokenSource.CreateLinkedTokenSource(
                cancellationToken
            );
            attemptCancellation.CancelAfter(_requestTimeout);

            HttpResponseMessage? response = null;
            byte[]? body = null;

            try
            {
                response = await _httpClient.GetAsync(url, attemptCancellation.Token);

                if (response.IsSuccessStatusCode)
                    body = await response.Content.ReadAsByteArrayAsync(attemptCancellation.Token);
            }
            catch (OperationCanceledException) when (!cancellationToken.IsCancellationRequested)
            {
                response?.Dispose();

                if (attempt >= MaxAttempts)
                    throw new HttpRequestException(
                        $"GET {url} timed out after {_requestTimeout.TotalSeconds:0}s."
                    );

                var delay = _retryDelay(attempt);
                Console.WriteLine(
                    $"    Timeout from {host}; retrying in {delay.TotalSeconds:0}s (attempt {attempt}/{MaxAttempts})"
                );

                await Task.Delay(delay, cancellationToken);
                continue;
            }
            catch (HttpRequestException) when (attempt < MaxAttempts)
            {
                response?.Dispose();

                var delay = _retryDelay(attempt);
                Console.WriteLine(
                    $"    Request to {host} failed; retrying in {delay.TotalSeconds:0}s (attempt {attempt}/{MaxAttempts})"
                );

                await Task.Delay(delay, cancellationToken);
                continue;
            }

            using (response)
            {
                if (response is not null && response.IsSuccessStatusCode)
                {
                    if (_useCache)
                    {
                        Directory.CreateDirectory(_cacheDirectory);
                        await File.WriteAllBytesAsync(cacheFile, body!, cancellationToken);
                    }

                    return body!;
                }

                if (response is not null
                    && (attempt >= MaxAttempts || !IsTransient(response.StatusCode)))
                    throw new HttpRequestException(
                        $"GET {url} failed with HTTP {(int)response.StatusCode} {response.ReasonPhrase}."
                    );

                if (response is null)
                    throw new HttpRequestException($"GET {url} failed before a response was received.");

                var delay = GetRetryDelay(response, attempt);
                Console.WriteLine(
                    $"    HTTP {(int)response.StatusCode} from {host}; retrying in {delay.TotalSeconds:0}s (attempt {attempt}/{MaxAttempts})"
                );

                await Task.Delay(delay, cancellationToken);
            }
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

        return DefaultRetryDelay(attempt);
    }

    private static TimeSpan DefaultRetryDelay(int attempt) =>
        TimeSpan.FromSeconds(Math.Pow(2, attempt + 1));
}
