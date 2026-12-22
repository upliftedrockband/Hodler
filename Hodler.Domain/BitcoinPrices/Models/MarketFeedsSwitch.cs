namespace Hodler.Domain.BitcoinPrices.Models;

/// <summary>
/// Whether the optional third-party feeds (bitcoin news headlines and the fear and greed index)
/// are active right now. Read on every news/sentiment call, so an administrator's change in the
/// settings screen takes effect immediately without a restart.
/// </summary>
public sealed class MarketFeedsSwitch
{
    private volatile bool _isEnabled = true;

    public bool IsEnabled => _isEnabled;

    public void Set(bool enabled) => _isEnabled = enabled;
}
