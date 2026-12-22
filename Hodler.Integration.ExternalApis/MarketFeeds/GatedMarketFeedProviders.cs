using Hodler.Domain.BitcoinNews.Models;
using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;

namespace Hodler.Integration.ExternalApis.MarketFeeds;

/// <summary>Returns headlines only while an administrator has the feeds switched on.</summary>
public sealed class GatedBitcoinNewsProvider(IBitcoinNewsProvider inner, MarketFeedsSwitch feedsSwitch)
    : IBitcoinNewsProvider
{
    private static readonly IReadOnlyList<BitcoinNewsArticle> None = [];

    public Task<IReadOnlyList<BitcoinNewsArticle>> GetLatestAsync(CancellationToken cancellationToken = default) =>
        feedsSwitch.IsEnabled ? inner.GetLatestAsync(cancellationToken) : Task.FromResult(None);

    public Task<IReadOnlyList<BitcoinNewsArticle>> RefreshAsync(CancellationToken cancellationToken = default) =>
        feedsSwitch.IsEnabled ? inner.RefreshAsync(cancellationToken) : Task.FromResult(None);
}

/// <summary>Reports the index as unavailable (204) while an administrator has the feeds switched off.</summary>
public sealed class GatedMarketSentimentProvider(IMarketSentimentProvider inner, MarketFeedsSwitch feedsSwitch)
    : IMarketSentimentProvider
{
    public Task<MarketSentimentReading?> GetLatestAsync(CancellationToken cancellationToken = default) =>
        feedsSwitch.IsEnabled ? inner.GetLatestAsync(cancellationToken) : Task.FromResult<MarketSentimentReading?>(null);
}
