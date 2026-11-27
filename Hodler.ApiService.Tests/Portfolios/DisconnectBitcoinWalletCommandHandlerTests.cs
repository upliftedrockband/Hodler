using Hodler.Application.Portfolios.Commands.DisconnectBitcoinWallet;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

public class DisconnectBitcoinWalletCommandHandlerTests
{
    [Fact]
    public async Task Handle_LoadsThePortfolioForTheAuthenticatedUser()
    {
        var userId = new UserId(Guid.NewGuid());
        var walletId = new BitcoinWalletId(Guid.NewGuid());
        var repository = new Mock<IPortfolioRepository>();
        repository
            .Setup(x => x.FindByAsync(userId, It.IsAny<CancellationToken>()))
            .ReturnsAsync((IPortfolio?)null);

        var handler = new DisconnectBitcoinWalletCommandHandler(
            repository.Object,
            new FakeTransactionService(),
            NullLogger<DisconnectBitcoinWalletCommandHandler>.Instance
        );

        var result = await handler.Handle(
            new DisconnectBitcoinWalletCommand(userId, walletId),
            CancellationToken.None
        );

        Assert.False(result.IsSuccess);
        repository.Verify(
            x => x.FindByAsync(userId, It.IsAny<CancellationToken>()),
            Times.Once
        );
        repository.Verify(
            x => x.StoreAsync(It.IsAny<IPortfolio>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    private sealed class FakeTransactionService : ITransactionService
    {
        public Task<ITransactionScope> BeginTransactionAsync(
            CancellationToken cancellationToken = default
        ) => Task.FromResult<ITransactionScope>(new FakeTransactionScope());

        private sealed class FakeTransactionScope : ITransactionScope
        {
            public Task CommitAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public Task RollbackAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public ValueTask DisposeAsync() => ValueTask.CompletedTask;
        }
    }
}
