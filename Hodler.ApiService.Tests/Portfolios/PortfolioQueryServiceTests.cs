using Hodler.Application;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Internal;

namespace Hodler.ApiService.Tests.Portfolios;

public class PortfolioQueryServiceTests
{
    [Fact]
    public async Task FindOrCreatePortfolioAsync_ReturnsCommittedPortfolioAfterConcurrentInsert()
    {
        var userId = new UserId(Guid.NewGuid());
        var existing = Portfolio.CreateNew(userId);
        var repository = new Mock<IPortfolioRepository>();
        repository
            .SetupSequence(x => x.FindByAsync(userId, It.IsAny<CancellationToken>()))
            .ReturnsAsync((IPortfolio?)null)
            .ReturnsAsync(existing);
        repository
            .Setup(x => x.StoreAsync(It.IsAny<IPortfolio>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(new DuplicatePortfolioException());

        using var provider = BuildProvider(repository);
        using var scope = provider.CreateScope();
        var service = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var result = await service.FindOrCreatePortfolioAsync(userId);

        Assert.Same(existing, result);
        repository.Verify(
            x => x.FindByAsync(userId, It.IsAny<CancellationToken>()),
            Times.Exactly(2)
        );
        repository.Verify(
            x => x.StoreAsync(It.IsAny<IPortfolio>(), It.IsAny<CancellationToken>()),
            Times.Once
        );
    }

    [Fact]
    public async Task FindOrCreatePortfolioAsync_RethrowsWhenConcurrentPortfolioCannotBeReloaded()
    {
        var userId = new UserId(Guid.NewGuid());
        var repository = new Mock<IPortfolioRepository>();
        repository
            .Setup(x => x.FindByAsync(userId, It.IsAny<CancellationToken>()))
            .ReturnsAsync((IPortfolio?)null);
        repository
            .Setup(x => x.StoreAsync(It.IsAny<IPortfolio>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(new DuplicatePortfolioException());

        using var provider = BuildProvider(repository);
        using var scope = provider.CreateScope();
        var service = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        await Assert.ThrowsAsync<DuplicatePortfolioException>(
            () => service.FindOrCreatePortfolioAsync(userId)
        );
    }

    private static ServiceProvider BuildProvider(Mock<IPortfolioRepository> repository)
    {
        var services = new ServiceCollection();
        services.AddApplication();
        services.AddSingleton(repository.Object);
        services.AddSingleton(Mock.Of<ICurrentBitcoinPriceProvider>());
        services.AddSingleton(Mock.Of<IHistoricalBitcoinPriceProvider>());
        services.AddSingleton(Mock.Of<ISystemClock>());
        return services.BuildServiceProvider();
    }
}
