using System.Text.Json.Serialization;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinDesk;

public class CoinDeskOhlcvResponse
{
    [JsonPropertyName("Data")]
    public CoinDeskCandle[] Data { get; init; } = null!;

    [JsonPropertyName("Err")]
    public Err Err { get; init; } = null!;
}