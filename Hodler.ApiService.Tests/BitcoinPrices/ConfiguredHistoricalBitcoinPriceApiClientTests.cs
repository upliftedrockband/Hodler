using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class ConfiguredHistoricalBitcoinPriceApiClientTests
{
    private static readonly DateOnly From = new(2026, 11, 1);
    private static readonly DateOnly To = new(2026, 11, 2);

    [Fact]
    public async Task Auto_WithoutACoinDeskKey_UsesCoinGeckoWithoutCallingCoinDesk()
    {
        var coinDesk = new Mock<ICoinDeskApiClient>();
        var coinGecko = CreateCoinGecko();

        var sut = CreateSut(coinDesk, coinGecko, new Dictionary<string, string?>());

        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, From, To);

        Assert.Single(prices);
        coinDesk.VerifyNoOtherCalls();
        coinGecko.Verify(
            x => x.GetHistoricalDailyBitcoinPricesAsync(
                FiatCurrency.UsDollar,
                From,
                To,
                It.IsAny<CancellationToken>()
            ),
            Times.Once
        );
    }

    [Fact]
    public async Task Auto_WithACoinDeskKey_UsesCoinDeskAndDoesNotFallBack()
    {
        var coinDesk = new Mock<ICoinDeskApiClient>();
        coinDesk
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([CreatePrice()]);

        var coinGecko = new Mock<ICoinGeckoApiClient>();

        var sut = CreateSut(
            coinDesk,
            coinGecko,
            new Dictionary<string, string?>
            {
                ["ExternalApis:CoinDesk:ApiKey"] = "key"
            }
        );

        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, From, To);

        Assert.Single(prices);
        coinGecko.VerifyNoOtherCalls();
    }

    [Fact]
    public async Task WhenCoinDeskReturnsNoCandles_FallsBackToCoinGecko()
    {
        var coinDesk = new Mock<ICoinDeskApiClient>();
        coinDesk
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([]);

        var coinGecko = CreateCoinGecko();

        var sut = CreateSut(
            coinDesk,
            coinGecko,
            new Dictionary<string, string?>
            {
                ["ExternalApis:CoinDesk:ApiKey"] = "key"
            }
        );

        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, From, To);

        Assert.Single(prices);
        coinGecko.Verify(
            x => x.GetHistoricalDailyBitcoinPricesAsync(
                FiatCurrency.UsDollar,
                From,
                To,
                It.IsAny<CancellationToken>()
            ),
            Times.Once
        );
    }

    [Fact]
    public async Task WhenCoinDeskRaisesADomainFailure_FallsBackToCoinGecko()
    {
        var coinDesk = new Mock<ICoinDeskApiClient>();
        coinDesk
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ThrowsAsync(DomainException.CreateFrom(new NoApiKeyProvidedFailure("CoinDesk API")));

        var coinGecko = CreateCoinGecko();

        var sut = CreateSut(
            coinDesk,
            coinGecko,
            new Dictionary<string, string?>
            {
                ["ExternalApis:HistoricalBitcoinPrices:Provider"] = "CoinDesk"
            }
        );

        var prices = await sut.GetHistoricalDailyBitcoinPricesAsync(FiatCurrency.UsDollar, From, To);

        Assert.Single(prices);
        coinGecko.Verify(
            x => x.GetHistoricalDailyBitcoinPricesAsync(
                FiatCurrency.UsDollar,
                From,
                To,
                It.IsAny<CancellationToken>()
            ),
            Times.Once
        );
    }

    private static ConfiguredHistoricalBitcoinPriceApiClient CreateSut(
        Mock<ICoinDeskApiClient> coinDesk,
        Mock<ICoinGeckoApiClient> coinGecko,
        IReadOnlyDictionary<string, string?> values
    )
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(values)
            .Build();

        return new ConfiguredHistoricalBitcoinPriceApiClient(
            coinDesk.Object,
            coinGecko.Object,
            configuration,
            NullLogger<ConfiguredHistoricalBitcoinPriceApiClient>.Instance
        );
    }

    private static Mock<ICoinGeckoApiClient> CreateCoinGecko()
    {
        var coinGecko = new Mock<ICoinGeckoApiClient>();
        coinGecko
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([CreatePrice()]);

        return coinGecko;
    }

    private static BitcoinPrice CreatePrice() =>
        new(From, FiatCurrency.UsDollar, new FiatAmount(65_000m, FiatCurrency.UsDollar));
}
