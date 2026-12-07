using Hodler.Application.BitcoinPrices.Services;
using Hodler.Domain.BitcoinPrices.Failures;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.BitcoinPrices.Services;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class HistoricalBitcoinPriceProviderTests
{
    private static readonly DateOnly StartDate = new(2026, 11, 27);
    private static readonly DateOnly EndDate = new(2026, 11, 29);

    [Fact]
    public async Task GetHistoricalPriceOfDateIntervalAsync_WhenEveryPriceIsStored_DoesNotCallTheSyncService()
    {
        // Arrange
        var repository = CreateRepository(
            [CreatePrice(StartDate, 60_000m), CreatePrice(StartDate.AddDays(1), 61_000m), CreatePrice(EndDate, 62_000m)]
        );
        var syncService = new Mock<IBitcoinPriceSyncService>();
        var sut = CreateSut(repository, syncService);

        // Act
        var prices = await sut.GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency.UsDollar,
            StartDate,
            EndDate
        );

        // Assert
        Assert.Equal(3, prices.Count);
        syncService.VerifyNoOtherCalls();
    }

    [Fact]
    public async Task GetHistoricalPriceOfDateIntervalAsync_WhenTheSyncFails_ReturnsTheStoredPricesInsteadOfThrowing()
    {
        // Arrange
        var repository = CreateRepository([CreatePrice(StartDate, 60_000m)]);
        var syncService = new Mock<IBitcoinPriceSyncService>();
        syncService
            .Setup(x => x.SyncMissingPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ThrowsAsync(new HttpRequestException("CoinGecko is rate limited"));

        var sut = CreateSut(repository, syncService);

        // Act
        var prices = await sut.GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency.UsDollar,
            StartDate,
            EndDate
        );

        // Assert
        var price = Assert.Single(prices);
        Assert.Equal(StartDate, price.Key);
        Assert.Equal(60_000m, price.Value.Price.Amount);
    }

    [Fact]
    public async Task GetHistoricalPriceOfDateIntervalAsync_WhenTheSyncReturnsTheMissingDates_MergesThemWithTheStoredOnes()
    {
        // Arrange
        var repository = CreateRepository([CreatePrice(StartDate, 60_000m)]);
        var syncService = new Mock<IBitcoinPriceSyncService>();
        syncService
            .Setup(x => x.SyncMissingPricesAsync(
                FiatCurrency.UsDollar,
                StartDate.AddDays(1),
                EndDate,
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync([CreatePrice(StartDate.AddDays(1), 61_000m), CreatePrice(EndDate, 62_000m)]);

        var sut = CreateSut(repository, syncService);

        // Act
        var prices = await sut.GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency.UsDollar,
            StartDate,
            EndDate
        );

        // Assert
        Assert.Equal(3, prices.Count);
        Assert.Equal(62_000m, prices[EndDate].Price.Amount);
    }

    [Fact]
    public async Task GetHistoricalPriceOnDateAsync_WhenThePriceCannotBeResolved_Throws()
    {
        // Arrange
        var repository = CreateRepository([]);
        var syncService = new Mock<IBitcoinPriceSyncService>();
        syncService
            .Setup(x => x.SyncMissingPricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ThrowsAsync(DomainException.CreateFrom(new NoApiKeyProvidedFailure("Historical price API")));

        var sut = CreateSut(repository, syncService);

        // Act & Assert
        await Assert.ThrowsAsync<KeyNotFoundException>(
            () => sut.GetHistoricalPriceOnDateAsync(FiatCurrency.UsDollar, EndDate)
        );
    }

    private static HistoricalBitcoinPriceProvider CreateSut(
        Mock<IBitcoinPriceRepository> repository,
        Mock<IBitcoinPriceSyncService> syncService
    ) =>
        new(
            repository.Object,
            syncService.Object,
            NullLogger<HistoricalBitcoinPriceProvider>.Instance
        );

    private static Mock<IBitcoinPriceRepository> CreateRepository(
        IReadOnlyCollection<IBitcoinPrice> prices
    )
    {
        var repository = new Mock<IBitcoinPriceRepository>();
        repository
            .Setup(x => x.RetrievePricesAsync(
                It.IsAny<FiatCurrency>(),
                It.IsAny<DateOnly>(),
                It.IsAny<DateOnly>(),
                It.IsAny<CancellationToken>()
            ))
            .ReturnsAsync(prices);

        return repository;
    }

    private static BitcoinPrice CreatePrice(DateOnly date, decimal close) =>
        new(date, FiatCurrency.UsDollar, new FiatAmount(close, FiatCurrency.UsDollar));
}
