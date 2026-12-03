using Hodler.Application.Portfolios.Commands.ChangeDisplayCurrency;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

public class ChangeDisplayCurrencyCommandHandlerTests
{
    [Fact]
    public async Task HandleAsync_WhenPortfolioIsMissing_ReturnsFailureInsteadOfThrowing()
    {
        var queryService = new Mock<IPortfolioQueryService>();
        queryService
            .Setup(x => x.FindPortfolioAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((IPortfolio?)null);

        var repository = new Mock<IPortfolioRepository>();
        var handler = new ChangeDisplayCurrencyCommandHandler(
            queryService.Object,
            repository.Object,
            new FakeTransactionService(),
            NullLogger<ChangeDisplayCurrencyCommandHandler>.Instance
        );

        var result = await handler.Handle(
            new ChangeDisplayCurrencyCommand(new UserId(Guid.NewGuid()), FiatCurrency.Euro),
            CancellationToken.None
        );

        Assert.False(result.IsSuccess);
        Assert.IsType<NoPortfolioFoundForUserFailure>(Assert.Single(result.Failures));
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
