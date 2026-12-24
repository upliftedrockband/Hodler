using System.Net;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Services;

/// <summary>
/// Runs a wallet's on-chain import outside any database transaction, then applies the result to a
/// freshly loaded portfolio inside a short transaction. A concurrency conflict reloads and
/// reapplies, so a trade, exchange or wallet added during a slow import is never overwritten.
/// </summary>
public class BitcoinWalletSyncRunner(
    IPortfolioRepository portfolioRepository,
    ITransactionService transactionService,
    IBitcoinBlockchainService blockchainService,
    IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
    IPortfolioSummaryBroadcaster portfolioSummaryBroadcaster,
    ILogger<BitcoinWalletSyncRunner> logger
)
{
    private const int MaxConcurrencyAttempts = 5;

    public async Task RunAsync(
        PortfolioId portfolioId,
        BitcoinWalletId walletId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(portfolioId);
        ArgumentNullException.ThrowIfNull(walletId);

        logger.LogInformation(
            "Importing history for wallet {WalletId} in portfolio {PortfolioId}",
            walletId,
            portfolioId
        );

        var snapshot = await portfolioRepository.FindByAsync(portfolioId, cancellationToken);

        if (snapshot is null)
        {
            logger.LogWarning(
                "Portfolio {PortfolioId} not found while syncing wallet {WalletId}",
                portfolioId,
                walletId
            );
            return;
        }

        var wallet = snapshot.BitcoinWallets.FindById(walletId);

        if (wallet is null)
        {
            logger.LogInformation(
                "Wallet {WalletId} is no longer connected in portfolio {PortfolioId}",
                walletId,
                portfolioId
            );
            return;
        }

        // Persist the pending marker before telling clients the import started, so a reload
        // during the fetch cannot overwrite Syncing with the previous failed result. Requests
        // queued by the command or connect flow already carry it; outbox retries may not.
        if (wallet.SyncRequestedAt is null)
        {
            var started = await MarkStartedAsync(portfolioId, walletId, cancellationToken);
            if (!started)
                return;
        }
        else
        {
            await portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(
                portfolioId,
                cancellationToken
            );
        }

        IResult<BitcoinWalletSyncData> fetchResult;

        try
        {
            fetchResult = await wallet.FetchSyncDataAsync(blockchainService, cancellationToken);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception)
        {
            var failureCode =
                exception is HttpRequestException { StatusCode: HttpStatusCode.BadRequest }
                    ? BitcoinWalletSyncFailureCodes.InvalidAddress
                    : BitcoinWalletSyncFailureCodes.ProviderError;

            await MarkFailedAsync(portfolioId, walletId, failureCode, cancellationToken);

            var statusCode = exception is HttpRequestException httpException
                ? (int?)httpException.StatusCode
                : null;

            logger.LogError(
                "Failed to import wallet {WalletId} in portfolio {PortfolioId}: {FailureCode} ({ExceptionType}, HTTP {StatusCode})",
                walletId,
                portfolioId,
                failureCode,
                exception.GetType().Name,
                statusCode
            );

            // Transient provider failures are retried by the outbox processor.
            throw;
        }

        if (!fetchResult.IsSuccess)
        {
            if (fetchResult.Failures.Any(failure => failure is BitcoinWalletIsNotConnectedFailure))
                return;

            var failureCode = fetchResult.Failures.Any(failure =>
                failure is BitcoinWalletHistoryMismatchFailure
            )
                ? BitcoinWalletSyncFailureCodes.HistoryMismatch
                : BitcoinWalletSyncFailureCodes.ProviderError;

            await MarkFailedAsync(portfolioId, walletId, failureCode, cancellationToken);

            logger.LogError(
                "Failed to import wallet {WalletId} in portfolio {PortfolioId}: {FailureCode}",
                walletId,
                portfolioId,
                failureCode
            );

            // A history mismatch is deterministic; surface it as a DomainException so the outbox
            // records the reason once instead of replaying the full import.
            if (failureCode == BitcoinWalletSyncFailureCodes.HistoryMismatch)
                fetchResult.Failures.ThrowIfAnyFailure();

            return;
        }

        IResult applyResult;

        try
        {
            applyResult = await ApplyWithRetryAsync(
                portfolioId,
                walletId,
                fetchResult.Value,
                cancellationToken
            );
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception)
        {
            // The fetch succeeded, so a failure here is usually a storage/infrastructure error.
            // Record it instead of leaving the pending marker stuck in Syncing.
            await MarkFailedAsync(
                portfolioId,
                walletId,
                BitcoinWalletSyncFailureCodes.ProviderError,
                cancellationToken
            );

            logger.LogError(
                "Failed to store imported history for wallet {WalletId} in portfolio {PortfolioId} ({ExceptionType})",
                walletId,
                portfolioId,
                exception.GetType().Name
            );

            throw;
        }

        if (!applyResult.IsSuccess)
        {
            logger.LogInformation(
                "Discarded import for wallet {WalletId} in portfolio {PortfolioId}: the wallet was disconnected",
                walletId,
                portfolioId
            );
            return;
        }

        logger.LogInformation(
            "Imported history for wallet {WalletId} in portfolio {PortfolioId}",
            walletId,
            portfolioId
        );
    }

    private async Task<IResult> ApplyWithRetryAsync(
        PortfolioId portfolioId,
        BitcoinWalletId walletId,
        BitcoinWalletSyncData data,
        CancellationToken cancellationToken
    )
    {
        for (var attempt = 1; attempt <= MaxConcurrencyAttempts; attempt++)
        {
            await using var transaction = await transactionService.BeginTransactionAsync(
                cancellationToken
            );

            try
            {
                var portfolio = await portfolioRepository.FindByAsync(portfolioId, cancellationToken);

                if (portfolio is null)
                    return new FailureResult(new BitcoinWalletIsNotConnectedFailure(walletId));

                var result = await portfolio.ApplyBitcoinWalletSyncAsync(
                    walletId,
                    data,
                    historicalBitcoinPriceProvider,
                    DateTimeOffset.UtcNow,
                    cancellationToken
                );

                if (!result.IsSuccess)
                    return new FailureResult(result.Failures);

                await portfolioRepository.StoreAsync(portfolio, cancellationToken);
                await transaction.CommitAsync(cancellationToken);

                var affectsPortfolio =
                    portfolio.BitcoinWallets.FindById(walletId)?.TreatTransactionsAsInvestments
                    == true;

                await portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(
                    portfolioId,
                    cancellationToken
                );

                if (affectsPortfolio)
                {
                    await portfolioSummaryBroadcaster.PushPortfolioSummaryAsync(
                        portfolioId,
                        cancellationToken
                    );
                    await portfolioSummaryBroadcaster.PushPortfolioChartUpdatedAsync(
                        portfolioId,
                        cancellationToken
                    );
                }

                return new SuccessResult();
            }
            catch (ConcurrencyConflictException) when (attempt < MaxConcurrencyAttempts)
            {
                await transaction.RollbackAsync(cancellationToken);
                await Task.Delay(TimeSpan.FromMilliseconds(50 * attempt), cancellationToken);
            }
        }

        throw new ConcurrencyConflictException();
    }

    /// <summary>
    /// Persists the pending state and pushes the start-of-import update. The outbox can retry a
    /// request after an earlier transient failure cleared the marker, so the runner restores it.
    /// </summary>
    private async Task<bool> MarkStartedAsync(
        PortfolioId portfolioId,
        BitcoinWalletId walletId,
        CancellationToken cancellationToken
    )
    {
        for (var attempt = 1; attempt <= MaxConcurrencyAttempts; attempt++)
        {
            await using var transaction = await transactionService.BeginTransactionAsync(
                cancellationToken
            );

            try
            {
                var portfolio = await portfolioRepository.FindByAsync(portfolioId, cancellationToken);

                if (portfolio is null)
                {
                    logger.LogWarning(
                        "Portfolio {PortfolioId} not found while starting sync for wallet {WalletId}",
                        portfolioId,
                        walletId
                    );
                    return false;
                }

                var wallet = portfolio.BitcoinWallets.FindById(walletId);
                if (wallet is null)
                {
                    logger.LogInformation(
                        "Wallet {WalletId} is no longer connected in portfolio {PortfolioId}",
                        walletId,
                        portfolioId
                    );
                    return false;
                }

                if (wallet.SyncRequestedAt is null)
                {
                    var result = portfolio.MarkBitcoinWalletSyncStarted(
                        walletId,
                        DateTimeOffset.UtcNow
                    );

                    if (!result.IsSuccess)
                        return false;

                    await portfolioRepository.StoreAsync(portfolio, cancellationToken);
                }

                await transaction.CommitAsync(cancellationToken);

                await portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(
                    portfolioId,
                    cancellationToken
                );

                return true;
            }
            catch (ConcurrencyConflictException) when (attempt < MaxConcurrencyAttempts)
            {
                await transaction.RollbackAsync(cancellationToken);
                await Task.Delay(TimeSpan.FromMilliseconds(50 * attempt), cancellationToken);
            }
        }

        throw new ConcurrencyConflictException();
    }

    private async Task MarkFailedAsync(
        PortfolioId portfolioId,
        BitcoinWalletId walletId,
        string failureCode,
        CancellationToken cancellationToken
    )
    {
        for (var attempt = 1; attempt <= MaxConcurrencyAttempts; attempt++)
        {
            await using var transaction = await transactionService.BeginTransactionAsync(
                cancellationToken
            );

            try
            {
                var portfolio = await portfolioRepository.FindByAsync(portfolioId, cancellationToken);

                if (portfolio is null)
                    return;

                var result = portfolio.MarkBitcoinWalletSyncFailed(
                    walletId,
                    DateTimeOffset.UtcNow,
                    failureCode
                );

                if (!result.IsSuccess)
                    return;

                await portfolioRepository.StoreAsync(portfolio, cancellationToken);
                await transaction.CommitAsync(cancellationToken);

                await portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(
                    portfolioId,
                    cancellationToken
                );

                return;
            }
            catch (ConcurrencyConflictException)
            {
                await transaction.RollbackAsync(cancellationToken);

                if (attempt == MaxConcurrencyAttempts)
                    return;

                await Task.Delay(TimeSpan.FromMilliseconds(50 * attempt), cancellationToken);
            }
        }
    }
}
