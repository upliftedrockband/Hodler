using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Mapster;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Commands.SyncWithExchange;

public class SyncWithExchangeCommandHandler(
    IServiceProvider serviceProvider,
    ITransactionService transactionService
) : TransactionalCommandHandlerBase<SyncWithExchangeCommand, PortfolioInfo>(transactionService)
{
    protected override async Task<PortfolioInfo> HandleCommandAsync(
        SyncWithExchangeCommand request,
        CancellationToken cancellationToken
    )
    {
        var domainService = serviceProvider
            .GetRequiredKeyedService<IPortfolioSyncService>(request.CryptoExchangeName);

        var portfolio = await domainService.SyncWithExchangeAsync(request.UserId, cancellationToken);

        return portfolio.Adapt<PortfolioInfo>();
    }
}