using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Exceptions;
using MediatR;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Shared;

public class QueryHandlerRetryTests
{
    [Fact]
    public void ShouldRetry_RetriesNonDomainFailuresAndNeverDomainFailures()
    {
        var handler = new TestQueryHandler();
        var domainFailure = DomainException.CreateFrom(
            new BitcoinWalletHistoryMismatchFailure(
                new BitcoinWalletId(Guid.NewGuid()),
                balance: 1m,
                flows: 0m
            )
        );

        Assert.True(handler.Retry(new InvalidOperationException("transient")));
        Assert.False(handler.Retry(domainFailure));
        Assert.False(handler.Retry(new AggregateDomainException([domainFailure])));
    }

    private sealed record TestQuery : IRequest<int>;

    private sealed class TestQueryHandler()
        : QueryHandler<TestQuery, int>(NullLogger.Instance)
    {
        public bool Retry(Exception exception) => ShouldRetry(exception);

        protected override Task<int> HandleQueryAsync(
            TestQuery request,
            CancellationToken cancellationToken
        ) => Task.FromResult(0);
    }
}
