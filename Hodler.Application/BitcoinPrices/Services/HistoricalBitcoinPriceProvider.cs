using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.BitcoinPrices.Services;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.BitcoinPrices.Services;

public class HistoricalBitcoinPriceProvider : IHistoricalBitcoinPriceProvider
{
    private readonly IBitcoinPriceRepository _bitcoinPriceRepository;
    private readonly IBitcoinPriceSyncService _bitcoinPriceSyncService;
    private readonly ILogger<HistoricalBitcoinPriceProvider> _logger;

    public HistoricalBitcoinPriceProvider(
        IBitcoinPriceRepository bitcoinPriceRepository,
        IBitcoinPriceSyncService bitcoinPriceSyncService,
        ILogger<HistoricalBitcoinPriceProvider> logger
    )
    {
        _bitcoinPriceRepository = bitcoinPriceRepository;
        _bitcoinPriceSyncService = bitcoinPriceSyncService;
        _logger = logger;
    }

    public async Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
        FiatCurrency fiatCurrency,
        DateOnly startDate,
        DateOnly endDate,
        CancellationToken cancellationToken = default
    )
    {
        var resultExpectedCount = endDate.DayNumber - startDate.DayNumber + 1;

        var existingPrices = await _bitcoinPriceRepository
            .RetrievePricesAsync(fiatCurrency, startDate, endDate, cancellationToken);

        var result = existingPrices
            .ToDictionary(x => x.Date, x => x);

        if (result.Count == resultExpectedCount)
            return result;

        var missingDates = new List<DateOnly>();
        for (var date = startDate; date <= endDate; date = date.AddDays(1))
        {
            if (result.ContainsKey(date))
                continue;

            missingDates.Add(date);
        }

        var missingPrices = await SyncMissingPricesAsync(
            fiatCurrency,
            missingDates.Min(),
            missingDates.Max(),
            cancellationToken
        );

        foreach (var price in missingPrices)
            result[price.Date] = price;

        return result;
    }

    public async Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
        FiatCurrency fiatCurrency,
        DateOnly date,
        CancellationToken cancellationToken = default
    )
    {
        var bitcoinPrices = await GetHistoricalPriceOfDateIntervalAsync(fiatCurrency, date, date, cancellationToken);
        if (bitcoinPrices.TryGetValue(date, out var bitcoinPrice))
        {
            return bitcoinPrice;
        }

        throw new KeyNotFoundException($"The historical price for the date {date} could not be found.");
    }

    /// <summary>
    /// The upstream API is rate limited, so a failed sync must not turn a portfolio read into an
    /// error. Whatever is already stored stays usable and the next request tries again once the
    /// client's quota gate reopens.
    /// </summary>
    private async Task<IReadOnlyCollection<IBitcoinPrice>> SyncMissingPricesAsync(
        FiatCurrency fiatCurrency,
        DateOnly startDate,
        DateOnly endDate,
        CancellationToken cancellationToken
    )
    {
        try
        {
            return await _bitcoinPriceSyncService.SyncMissingPricesAsync(
                fiatCurrency,
                startDate,
                endDate,
                cancellationToken
            );
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (DomainException exception)
        {
            _logger.LogError(
                "Could not synchronize bitcoin prices in {Currency} between {StartDate} and {EndDate} ({ExceptionType})",
                fiatCurrency.Ticker,
                startDate,
                endDate,
                exception.GetType().Name
            );
        }
        catch (Exception exception)
        {
            _logger.LogWarning(
                "Could not synchronize bitcoin prices in {Currency} between {StartDate} and {EndDate} ({ExceptionType})",
                fiatCurrency.Ticker,
                startDate,
                endDate,
                exception.GetType().Name
            );
        }

        return [];
    }
}
