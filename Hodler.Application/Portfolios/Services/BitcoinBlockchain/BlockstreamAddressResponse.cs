using System.Text.Json.Serialization;

namespace Hodler.Application.Portfolios.Services.BitcoinBlockchain;

public class BlockstreamAddressResponse
{
    [JsonPropertyName("address")]
    public string Address { get; set; } = null!;

    [JsonPropertyName("chain_stats")]
    public BlockstreamBitcoinStatistics ChainStatistics { get; set; } = null!;

    [JsonPropertyName("mempool_stats")]
    public BlockstreamBitcoinStatistics MempoolStatistics { get; set; } = null!;
}