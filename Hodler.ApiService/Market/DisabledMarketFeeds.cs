using Hodler.Domain.BitcoinNews.Models;
using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;

namespace Hodler.ApiService.Market;

/// <summary>
/// Configuration switch for the optional third-party market feeds (news headlines and the
/// fear and greed index). Node installs (Umbrel, Start9) can turn them off so the instance
/// only talks to its own node and the price sources the portfolio needs.
/// </summary>
public static class MarketFeeds
{
    public const string EnabledKey = "Market:ExternalFeedsEnabled";

    public static bool AreEnabled(IConfiguration configuration) =>
        configuration.GetValue(EnabledKey, true);
}

/// <summary>Answers the news card with an empty list without contacting any publisher.</summary>
public sealed class DisabledBitcoinNewsProvider : IBitcoinNewsProvider
{
    public Task<IReadOnlyList<BitcoinNewsArticle>> GetLatestAsync(
        CancellationToken cancellationToken = default
    ) => Task.FromResult<IReadOnlyList<BitcoinNewsArticle>>([]);

    public Task<IReadOnlyList<BitcoinNewsArticle>> RefreshAsync(
        CancellationToken cancellationToken = default
    ) => Task.FromResult<IReadOnlyList<BitcoinNewsArticle>>([]);
}

/// <summary>Reports the index as unavailable (204) without contacting alternative.me.</summary>
public sealed class DisabledMarketSentimentProvider : IMarketSentimentProvider
{
    public Task<MarketSentimentReading?> GetLatestAsync(
        CancellationToken cancellationToken = default
    ) => Task.FromResult<MarketSentimentReading?>(null);
}
