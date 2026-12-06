namespace Hodler.Domain.BitcoinPrices.Ports;

/// <summary>
/// CoinGecko's public market-chart API. It needs no API key and covers the recent window,
/// which makes it the keyless fallback when CoinDesk is not configured or is rate limited.
/// </summary>
public interface ICoinGeckoApiClient : IHistoricalBitcoinPriceApiClient;
