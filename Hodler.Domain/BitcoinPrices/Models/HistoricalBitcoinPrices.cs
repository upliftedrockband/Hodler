using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.BitcoinPrices.Models;

/// <summary>
/// The historical closes a batch of transactions needs, loaded with at most two
/// range requests (display currency and USD) instead of one provider round trip
/// per transaction. A large exchange import can contain thousands of trades on
/// hundreds of distinct dates, so per-date lookups dominate its runtime.
/// </summary>
public sealed class HistoricalBitcoinPrices
{
    private static readonly IReadOnlyDictionary<DateOnly, IBitcoinPrice> NoPrices =
        new Dictionary<DateOnly, IBitcoinPrice>();

    private readonly FiatCurrency _displayCurrency;
    private readonly IReadOnlyDictionary<DateOnly, IBitcoinPrice> _displayCurrencyPrices;
    private readonly IReadOnlyDictionary<DateOnly, IBitcoinPrice> _usdPrices;

    private HistoricalBitcoinPrices(
        FiatCurrency displayCurrency,
        IReadOnlyDictionary<DateOnly, IBitcoinPrice> displayCurrencyPrices,
        IReadOnlyDictionary<DateOnly, IBitcoinPrice> usdPrices
    )
    {
        _displayCurrency = displayCurrency;
        _displayCurrencyPrices = displayCurrencyPrices;
        _usdPrices = usdPrices;
    }

    /// <summary>
    /// Loads every close between the earliest and latest of <paramref name="dates"/>.
    /// The USD series is loaded separately unless it is the display currency, so a
    /// transaction's USD amount and market price never need another lookup.
    /// </summary>
    public static async Task<HistoricalBitcoinPrices> LoadAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency displayCurrency,
        IReadOnlyCollection<DateOnly> dates,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);
        ArgumentNullException.ThrowIfNull(displayCurrency);
        ArgumentNullException.ThrowIfNull(dates);

        if (dates.Count == 0)
            return new HistoricalBitcoinPrices(displayCurrency, NoPrices, NoPrices);

        var startDate = dates.Min();
        var endDate = dates.Max();

        var displayCurrencyPrices = await historicalBitcoinPriceProvider
            .GetHistoricalPriceOfDateIntervalAsync(displayCurrency, startDate, endDate, cancellationToken);

        var usdPrices = displayCurrency.IsUsDollar()
            ? displayCurrencyPrices
            : await historicalBitcoinPriceProvider
                .GetHistoricalPriceOfDateIntervalAsync(FiatCurrency.UsDollar, startDate, endDate, cancellationToken);

        return new HistoricalBitcoinPrices(displayCurrency, displayCurrencyPrices, usdPrices);
    }

    /// <summary>
    /// Returns the close for <paramref name="date"/> in the display currency or USD,
    /// mirroring <see cref="IHistoricalBitcoinPriceProvider.GetHistoricalPriceOnDateAsync"/>
    /// by throwing when the provider had no price for that day.
    /// </summary>
    public IBitcoinPrice PriceOn(FiatCurrency currency, DateOnly date)
    {
        ArgumentNullException.ThrowIfNull(currency);

        IReadOnlyDictionary<DateOnly, IBitcoinPrice> prices;

        if (currency.IsUsDollar())
            prices = _usdPrices;
        else if (currency.Id == _displayCurrency.Id)
            prices = _displayCurrencyPrices;
        else
            throw new ArgumentOutOfRangeException(
                nameof(currency),
                currency.Ticker,
                $"Only the display currency ({_displayCurrency.Ticker}) and USD prices were loaded."
            );

        if (prices.TryGetValue(date, out var price))
            return price;

        throw new KeyNotFoundException($"The historical price for the date {date} could not be found.");
    }
}
