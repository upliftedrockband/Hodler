using Hodler.Application.Portfolios.Services;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Shared.Events;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.EventHandler;

/// <summary>
/// Imports the complete on-chain history of a newly connected wallet. The command only persists
/// addresses and the outbox event, so this potentially long-running blockchain work runs after
/// the request has completed.
/// </summary>
public class BitcoinWalletConnectedEventHandler(
    BitcoinWalletSyncRunner syncRunner,
    ILogger<BitcoinWalletConnectedEventHandler> logger
) : IDomainEventHandler<BitcoinWalletConnected>
{
    public Task HandleAsync(
        BitcoinWalletConnected domainEvent,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(domainEvent);

        logger.LogDebug(
            "Handling connected wallet {WalletId} in portfolio {PortfolioId}",
            domainEvent.BitcoinWalletId,
            domainEvent.PortfolioId
        );

        return syncRunner.RunAsync(
            domainEvent.PortfolioId,
            domainEvent.BitcoinWalletId,
            cancellationToken
        );
    }
}
