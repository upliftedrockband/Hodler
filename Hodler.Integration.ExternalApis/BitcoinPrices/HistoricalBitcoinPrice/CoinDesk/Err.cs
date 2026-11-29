using System.Text.Json.Serialization;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinDesk;

public class Err
{
    [JsonPropertyName("type")]
    public long Type { get; init; }

    [JsonPropertyName("message")]
    public string? Message { get; init; }
}
