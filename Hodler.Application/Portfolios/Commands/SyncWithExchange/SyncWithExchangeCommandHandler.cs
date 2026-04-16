using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Mapster;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.SyncWithExchange;

public class SyncWithExchangeCommandHandler(
    IServiceProvider serviceProvider,
    ITransactionService transactionService,
    ILogger<SyncWithExchangeCommandHandler> logger
) : CommandHandler<SyncWithExchangeCommand, PortfolioInfo>(transactionService, logger)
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