using System.Text.Json;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinGecko;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class CoinGeckoApiClientTests
{
    [Fact]
    public void Parse_KeepsTheLastSampleOfEachUtcDayAndSkipsOutOfRangeDays()
    {
        const string json = """
            {
              "prices": [
                [1793577600000, 100.0],
                [1793581200000, 110.0],
                [1793664000000, 120.0],
                [1793746800000, 125.0],
                [1793836800000, 130.0]
              ]
            }
            """;

        using var document = JsonDocument.Parse(json);

        var prices = CoinGeckoApiClient.Parse(
            FiatCurrency.UsDollar,
            new DateOnly(2026, 11, 2),
            new DateOnly(2026, 11, 3),
            document.RootElement
        );

        Assert.Equal(2, prices.Count);
        Assert.Equal(new DateOnly(2026, 11, 2), prices.First().Date);
        Assert.Equal(110m, prices.First().Price.Amount);
        Assert.Equal(new DateOnly(2026, 11, 3), prices.Last().Date);
        Assert.Equal(125m, prices.Last().Price.Amount);
    }

    [Fact]
    public void Parse_ReturnsEmptyWhenThePayloadHasNoPrices()
    {
        using var document = JsonDocument.Parse("""{ "market_caps": [] }""");

        var prices = CoinGeckoApiClient.Parse(
            FiatCurrency.Euro,
            new DateOnly(2026, 11, 1),
            new DateOnly(2026, 11, 2),
            document.RootElement
        );

        Assert.Empty(prices);
    }
}
