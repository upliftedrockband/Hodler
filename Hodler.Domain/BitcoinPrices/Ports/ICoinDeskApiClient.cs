namespace Hodler.Domain.BitcoinPrices.Ports;

/// <summary>
/// CoinDesk's historical candle API. Kept as its own interface so the configured selector can
/// distinguish the primary provider from a keyless fallback.
/// </summary>
public interface ICoinDeskApiClient : IHistoricalBitcoinPriceApiClient;
