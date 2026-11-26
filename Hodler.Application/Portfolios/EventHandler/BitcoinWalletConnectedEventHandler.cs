using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.EventHandler;

/// <summary>
/// Imports the complete on-chain history of a newly connected wallet. The command
/// only persists addresses and the outbox event, so this potentially long-running
/// Blockstream work runs after the request has completed.
/// </summary>
public class BitcoinWalletConnectedEventHandler(
    IPortfolioRepository portfolioRepository,
    IBitcoinBlockchainService blockchainService,
    IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
    IPortfolioSummaryBroadcaster portfolioSummaryBroadcaster,
    ILogger<BitcoinWalletConnectedEventHandler> logger
) : IDomainEventHandler<BitcoinWalletConnected>
{
    public async Task HandleAsync(
        BitcoinWalletConnected domainEvent,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(domainEvent);

        logger.LogInformation(
            "Importing history for connected wallet {WalletId} in portfolio {PortfolioId}",
            domainEvent.BitcoinWalletId,
            domainEvent.PortfolioId
        );

        var portfolio = await portfolioRepository.FindByAsync(
            domainEvent.PortfolioId,
            cancellationToken
        );

        if (portfolio is null)
        {
            logger.LogWarning(
                "Portfolio {PortfolioId} not found while syncing connected wallet {WalletId}",
                domainEvent.PortfolioId,
                domainEvent.BitcoinWalletId
            );
            return;
        }

        var syncResult = await portfolio.SyncBitcoinWalletAsync(
            domainEvent.BitcoinWalletId,
            blockchainService,
            historicalBitcoinPriceProvider,
            cancellationToken
        );

        if (!syncResult.IsSuccess)
        {
            logger.LogError(
                "Failed to sync connected wallet {WalletId} in portfolio {PortfolioId}: {Failures}",
                domainEvent.BitcoinWalletId,
                domainEvent.PortfolioId,
                string.Join(" ", syncResult.Failures.Select(failure => failure.Code))
            );

            // History failures are deterministic. Surface them as a DomainException so the
            // outbox records the reason once instead of replaying the full import.
            if (syncResult.Failures.Any(failure => failure is BitcoinWalletHistoryMismatchFailure))
                syncResult.Failures.ThrowIfAnyFailure();

            return;
        }

        await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        await portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(
            domainEvent.PortfolioId,
            cancellationToken
        );

        await portfolioSummaryBroadcaster.PushPortfolioSummaryAsync(
            domainEvent.PortfolioId,
            cancellationToken
        );

        logger.LogInformation(
            "Imported history for connected wallet {WalletId} in portfolio {PortfolioId}",
            domainEvent.BitcoinWalletId,
            domainEvent.PortfolioId
        );
    }
}
