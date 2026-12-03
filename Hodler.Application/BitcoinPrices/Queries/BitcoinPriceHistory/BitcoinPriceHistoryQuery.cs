using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;
using MediatR;

namespace Hodler.Application.BitcoinPrices.Queries.BitcoinPriceHistory;

/// <summary>
/// Reads the stored daily closes of one bitcoin between two days, in reading order.
/// The insights page uses it to show which sessions actually moved the price, so it asks for a
/// window of closes in one request instead of one lookup per day.
/// </summary>
public class BitcoinPriceHistoryQuery : IRequest<IReadOnlyCollection<IBitcoinPrice>>
{
    /// <summary>
    /// The longest window a caller may ask for. A month is all the client needs, and the cap keeps
    /// a stray request from turning into a multi-year price sync.
    /// </summary>
    public const int MaxDays = 400;

    public FiatCurrency FiatCurrency { get; }
    public DateOnly From { get; }
    public DateOnly To { get; }

    public BitcoinPriceHistoryQuery(FiatCurrency fiatCurrency, DateOnly from, DateOnly to)
    {
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        if (to < from)
            throw new ArgumentException("The end date must not be before the start date.", nameof(to));

        if (to.DayNumber - from.DayNumber >= MaxDays)
            throw new ArgumentException($"A price history window can span at most {MaxDays} days.", nameof(to));

        FiatCurrency = fiatCurrency;
        From = from;
        To = to;
    }
}
