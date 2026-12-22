using Hodler.Application.Portfolios.Services;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Shared.Events;

namespace Hodler.Application.Portfolios.EventHandler;

/// <summary>
/// Runs a user-requested retry of a wallet import through the same runner as the initial connect.
/// </summary>
public class BitcoinWalletSyncRequestedEventHandler(BitcoinWalletSyncRunner syncRunner)
    : IDomainEventHandler<BitcoinWalletSyncRequested>
{
    public Task HandleAsync(
        BitcoinWalletSyncRequested domainEvent,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(domainEvent);

        return syncRunner.RunAsync(
            domainEvent.PortfolioId,
            domainEvent.BitcoinWalletId,
            cancellationToken
        );
    }
}
