using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Queries.ConnectedWallets;

public class ConnectedWalletsQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : RetryQueryHandlerBase<ConnectedWalletsQuery, IReadOnlyCollection<IBitcoinWallet>>
{
    protected override async Task<IReadOnlyCollection<IBitcoinWallet>> HandleQueryAsync(
        ConnectedWalletsQuery query,
        CancellationToken cancellationToken
    )
    {
        using var scope = serviceScopeFactory.CreateScope();

        var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var wallets = await portfolioQueryService
            .RetrieveBitcoinWalletsAsync(query.UserId, cancellationToken);

        return wallets;
    }
}