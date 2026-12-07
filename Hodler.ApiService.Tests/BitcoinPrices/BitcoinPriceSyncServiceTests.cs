using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.BitcoinPrices.Services;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Internal;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class BitcoinPriceSyncServiceTests
{
    private static readonly DateOnly Today = new(2026, 11, 29);
    private static readonly DateTimeOffset Now = new(2026, 11, 29, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public async Task SyncMissingPricesAsync_WhenOnlyTodayIsMissing_UsesTheCurrentPriceInsteadOfTheHistoricalApi()
    {
        // Arrange
        var historicalPriceClient = CreateHistoricalPriceClient();
        var currentPrice = CreateCurrentPriceProvider(65_000m);
        var repository = CreateRepository(out var stored);
        var sut = CreateSut(historicalPriceClient, currentPrice, repository);

        // Act
        var prices = await sut.SyncMissingPricesAsync(FiatCurrency.UsDollar, Today, Today);

        // Assert
        historicalPriceClient.Verify(
            x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ),
            Times.Never
        );

        var price = Assert.Single(prices);
        Assert.Equal(Today, price.Date);
        Assert.Equal(65_000m, price.Price.Amount);
        Assert.Equal(FiatCurrency.UsDollar, price.Currency);
        Assert.Same(prices, stored.Single());
    }

    [Fact]
    public async Task SyncMissingPricesAsync_WhenTheRangeEndsToday_RequestsClosedDaysAndValuesTodayFromTheSpotPrice()
    {
        // Arrange
        var historicalPriceClient = CreateHistoricalPriceClient();
        historicalPriceClient
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync(
            [
                CreatePrice(Today.AddDays(-2), 60_000m),
                CreatePrice(Today.AddDays(-1), 61_000m)
            ]);

        var currentPrice = CreateCurrentPriceProvider(65_000m);
        var repository = CreateRepository(out var stored);
        var sut = CreateSut(historicalPriceClient, currentPrice, repository);

        // Act
        var prices = await sut.SyncMissingPricesAsync(
            FiatCurrency.UsDollar,
            Today.AddDays(-2),
            Today
        );

        // Assert
        historicalPriceClient.Verify(
            x => x.GetHistoricalDailyBitcoinPricesAsync(
                FiatCurrency.UsDollar,
                Today.AddDays(-2),
                Today.AddDays(-1),
                It.IsAny<CancellationToken>()
            ),
            Times.Once
        );

        Assert.Equal(3, prices.Count);
        Assert.Equal(65_000m, prices.Single(x => x.Date == Today).Price.Amount);
        Assert.Equal(3, stored.Single().Count);
    }

    [Fact]
    public async Task SyncMissingPricesAsync_WhenTheRangeIsInThePast_DoesNotAskForTheCurrentPrice()
    {
        // Arrange
        var historicalPriceClient = CreateHistoricalPriceClient();
        historicalPriceClient
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([CreatePrice(Today.AddDays(-10), 50_000m)]);

        var currentPrice = CreateCurrentPriceProvider(65_000m);
        var repository = CreateRepository(out _);
        var sut = CreateSut(historicalPriceClient, currentPrice, repository);

        // Act
        var prices = await sut.SyncMissingPricesAsync(
            FiatCurrency.UsDollar,
            Today.AddDays(-10),
            Today.AddDays(-10)
        );

        // Assert
        currentPrice.Verify(
            x => x.GetCurrentBitcoinPriceAsync(It.IsAny<FiatCurrency>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
        Assert.Single(prices);
    }

    [Fact]
    public async Task SyncMissingPricesAsync_WhenTheCurrentPriceIsUnavailable_StillStoresTheHistoricalPrices()
    {
        // Arrange
        var historicalPriceClient = CreateHistoricalPriceClient();
        historicalPriceClient
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([CreatePrice(Today.AddDays(-1), 61_000m)]);

        var currentPrice = CreateCurrentPriceProvider(65_000m);
        currentPrice
            .Setup(x => x.GetCurrentBitcoinPriceAsync(It.IsAny<FiatCurrency>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(new HttpRequestException("Bitpanda is unavailable"));

        var repository = CreateRepository(out var stored);
        var sut = CreateSut(historicalPriceClient, currentPrice, repository);

        // Act
        var prices = await sut.SyncMissingPricesAsync(
            FiatCurrency.UsDollar,
            Today.AddDays(-1),
            Today
        );

        // Assert
        Assert.Single(prices);
        Assert.Equal(Today.AddDays(-1), prices.Single().Date);
        Assert.Single(stored.Single());
    }

    [Fact]
    public async Task SyncMissingPricesAsync_WithAnInvertedRange_DoesNothing()
    {
        // Arrange
        var historicalPriceClient = CreateHistoricalPriceClient();
        var currentPrice = CreateCurrentPriceProvider(65_000m);
        var repository = CreateRepository(out var stored);
        var sut = CreateSut(historicalPriceClient, currentPrice, repository);

        // Act
        var prices = await sut.SyncMissingPricesAsync(FiatCurrency.UsDollar, Today, Today.AddDays(-1));

        // Assert
        Assert.Empty(prices);
        Assert.Empty(stored);
        historicalPriceClient.VerifyNoOtherCalls();
        currentPrice.VerifyNoOtherCalls();
    }

    private static BitcoinPriceSyncService CreateSut(
        Mock<IHistoricalBitcoinPriceApiClient> historicalPriceClient,
        Mock<ICurrentBitcoinPriceProvider> currentPrice,
        Mock<IBitcoinPriceRepository> repository
    )
    {
        var clock = new Mock<ISystemClock>();
        clock.SetupGet(x => x.UtcNow).Returns(Now);

        return new BitcoinPriceSyncService(
            historicalPriceClient.Object,
            currentPrice.Object,
            repository.Object,
            clock.Object,
            NullLogger<BitcoinPriceSyncService>.Instance
        );
    }

    private static Mock<IHistoricalBitcoinPriceApiClient> CreateHistoricalPriceClient()
    {
        var historicalPriceClient = new Mock<IHistoricalBitcoinPriceApiClient>();
        historicalPriceClient
            .Setup(x => x.GetHistoricalDailyBitcoinPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([]);

        return historicalPriceClient;
    }

    private static Mock<ICurrentBitcoinPriceProvider> CreateCurrentPriceProvider(decimal price)
    {
        var currentPrice = new Mock<ICurrentBitcoinPriceProvider>();
        currentPrice
            .Setup(x => x.GetCurrentBitcoinPriceAsync(It.IsAny<FiatCurrency>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((FiatCurrency currency, CancellationToken _) => new FiatAmount(price, currency));

        return currentPrice;
    }

    private static Mock<IBitcoinPriceRepository> CreateRepository(
        out List<IReadOnlyCollection<IBitcoinPrice>> stored
    )
    {
        var records = new List<IReadOnlyCollection<IBitcoinPrice>>();
        stored = records;

        var repository = new Mock<IBitcoinPriceRepository>();
        repository
            .Setup(x => x.StoreAsync(It.IsAny<IReadOnlyCollection<IBitcoinPrice>>(), It.IsAny<CancellationToken>()))
            .Callback<IReadOnlyCollection<IBitcoinPrice>, CancellationToken>((prices, _) => records.Add(prices))
            .Returns(Task.CompletedTask);

        return repository;
    }

    private static BitcoinPrice CreatePrice(DateOnly date, decimal close) =>
        new(date, FiatCurrency.UsDollar, new FiatAmount(close, FiatCurrency.UsDollar));
}
