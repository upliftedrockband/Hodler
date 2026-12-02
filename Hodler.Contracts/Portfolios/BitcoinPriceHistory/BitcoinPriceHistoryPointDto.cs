using Hodler.Contracts.Shared;

namespace Hodler.Contracts.Portfolios.BitcoinPriceHistory;

/// <summary>
/// One stored daily close of a bitcoin, used by the client to describe how the price has moved
/// over a window instead of charting or inventing a series.
/// </summary>
public class BitcoinPriceHistoryPointDto
{
    public DateOnly Date { get; set; }
    public FiatAmountDto Price { get; set; } = null!;
}
