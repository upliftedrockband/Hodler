using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Queries.ConnectedWallets;

public class ConnectedWalletsQueryHandler(IServiceScopeFactory serviceScopeFactory, ILogger<ConnectedWalletsQueryHandler> logger)
    : QueryHandler<ConnectedWalletsQuery, IReadOnlyCollection<IBitcoinWallet>>(logger)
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