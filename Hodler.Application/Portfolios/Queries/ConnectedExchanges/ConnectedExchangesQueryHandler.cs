using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Queries.ConnectedExchanges;

public class ConnectedExchangesQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : RetryQueryHandlerBase<ConnectedExchangesQuery, IReadOnlyCollection<IConnectedExchange>>
{
    protected override async Task<IReadOnlyCollection<IConnectedExchange>> HandleQueryAsync(
        ConnectedExchangesQuery query,
        CancellationToken cancellationToken
    )
    {
        using var scope = serviceScopeFactory.CreateScope();
        var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var exchanges = await portfolioQueryService
            .RetrieveConnectedExchangesAsync(query.UserId, cancellationToken);

        return exchanges;
    }
}