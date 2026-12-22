using System.Text.Json.Serialization;

namespace Hodler.Application.Portfolios.Services.BitcoinBlockchain;

public class EsploraAddressResponse
{
    [JsonPropertyName("address")]
    public string Address { get; set; } = null!;

    [JsonPropertyName("chain_stats")]
    public EsploraAddressStatistics ChainStatistics { get; set; } = null!;

    [JsonPropertyName("mempool_stats")]
    public EsploraAddressStatistics MempoolStatistics { get; set; } = null!;
}
