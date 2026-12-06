using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice;

/// <summary>
/// Chooses the historical price source for a deployment. CoinDesk is used when a key is
/// configured, CoinGecko otherwise; when CoinDesk has no data (missing key, exhausted quota or a
/// transient failure) the request falls back to the keyless provider. The embedded seed already
/// covers the older history, so the fallback only has to fill the recent window.
/// </summary>
public sealed class ConfiguredHistoricalBitcoinPriceApiClient(
    ICoinDeskApiClient coinDesk,
    ICoinGeckoApiClient coinGecko,
    IConfiguration configuration,
    ILogger<ConfiguredHistoricalBitcoinPriceApiClient> logger
) : IHistoricalBitcoinPriceApiClient
{
    private const string ProviderConfigurationPath = "ExternalApis:HistoricalBitcoinPrices:Provider";
    private const string CoinDeskApiKeyConfigurationPath = "ExternalApis:CoinDesk:ApiKey";

    internal const string AutoProvider = "Auto";
    internal const string CoinDeskProvider = "CoinDesk";
    internal const string CoinGeckoProvider = "CoinGecko";

    public async Task<IReadOnlyCollection<IBitcoinPrice>> GetHistoricalDailyBitcoinPricesAsync(
        FiatCurrency fiatCurrency,
        DateOnly startDate,
        DateOnly endDate,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        if (startDate > endDate)
            return [];

        var provider = ResolveProvider();

        if (provider == CoinGeckoProvider)
            return await coinGecko.GetHistoricalDailyBitcoinPricesAsync(
                fiatCurrency,
                startDate,
                endDate,
                cancellationToken
            );

        try
        {
            var prices = await coinDesk.GetHistoricalDailyBitcoinPricesAsync(
                fiatCurrency,
                startDate,
                endDate,
                cancellationToken
            );

            if (prices.Count > 0)
                return prices;

            logger.LogInformation(
                "CoinDesk returned no historical prices for {Currency} {StartDate}..{EndDate}; falling back to CoinGecko",
                fiatCurrency.Ticker,
                startDate,
                endDate
            );
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (DomainException exception)
        {
            // A missing key must not break a keyless deployment. Log it and use the public
            // fallback, which is exactly what a user without a CoinDesk account expects.
            logger.LogWarning(
                exception,
                "CoinDesk is not available for {Currency} {StartDate}..{EndDate}; falling back to CoinGecko",
                fiatCurrency.Ticker,
                startDate,
                endDate
            );
        }

        return await coinGecko.GetHistoricalDailyBitcoinPricesAsync(
            fiatCurrency,
            startDate,
            endDate,
            cancellationToken
        );
    }

    private string ResolveProvider()
    {
        var configured = configuration[ProviderConfigurationPath];

        if (string.Equals(configured, CoinGeckoProvider, StringComparison.OrdinalIgnoreCase))
            return CoinGeckoProvider;

        if (string.Equals(configured, CoinDeskProvider, StringComparison.OrdinalIgnoreCase))
            return CoinDeskProvider;

        // Auto (the default): a configured CoinDesk key opts in to the primary provider,
        // everything else starts with the keyless one.
        return string.IsNullOrWhiteSpace(configuration[CoinDeskApiKeyConfigurationPath])
            ? CoinGeckoProvider
            : CoinDeskProvider;
    }
}
