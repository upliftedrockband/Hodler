using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Services;
using MediatR;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Queries.ConnectedExchanges;

public class ConnectedExchangesQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : IRequestHandler<ConnectedExchangesQuery, IReadOnlyCollection<IConnectedExchange>>
{
    public async Task<IReadOnlyCollection<IConnectedExchange>> Handle(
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