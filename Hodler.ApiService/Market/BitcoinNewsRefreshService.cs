using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Integration.ExternalApis.BitcoinNews;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Market;

/// <summary>
/// Keeps the cached Bitcoin headline list warm.
///
/// The list is refreshed once at startup and then on a timer, so the insights
/// page reads a cache entry instead of waiting on two publishers. Failures are
/// logged and retried on the next tick: a headline list is never worth failing a
/// host over.
/// </summary>
public sealed class BitcoinNewsRefreshService(
    IBitcoinNewsProvider provider,
    IOptions<BitcoinNewsOptions> options,
    ILogger<BitcoinNewsRefreshService> logger
) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var interval = TimeSpan.FromMinutes(Math.Max(1, options.Value.RefreshIntervalMinutes));

        while (!stoppingToken.IsCancellationRequested)
        {
            await RefreshAsync(stoppingToken);

            try
            {
                await Task.Delay(interval, stoppingToken);
            }
            catch (OperationCanceledException)
            {
                break;
            }
        }
    }

    private async Task RefreshAsync(CancellationToken stoppingToken)
    {
        try
        {
            var articles = await provider.RefreshAsync(stoppingToken);
            logger.LogInformation(
                "Refreshed the Bitcoin news cache with {ArticleCount} article(s)",
                articles.Count
            );
        }
        catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
        {
            // Host is stopping; nothing to report.
        }
        catch (Exception exception)
        {
            logger.LogWarning(
                "Could not refresh the Bitcoin news cache ({ExceptionType})",
                exception.GetType().Name
            );
        }
    }
}
