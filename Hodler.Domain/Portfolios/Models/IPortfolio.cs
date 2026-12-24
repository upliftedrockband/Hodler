using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Aggregate;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Internal;

namespace Hodler.Domain.Portfolios.Models;

public interface IPortfolio : IAggregateRoot<IPortfolio>
{
    PortfolioId Id { get; }
    UserId UserId { get; }
    FiatCurrency DisplayCurrency { get; }
    public int TaxExemptionMinimumHoldingPeriod { get; }
    IManualTransactions ManualTransactions { get; }
    IBitcoinWallets BitcoinWallets { get; }
    IConnectedExchanges ConnectedExchanges { get; }

    Task<SyncResult<IPortfolio>> SyncTransactionsFromExchangeAsync(
        IReadOnlyCollection<TransactionInfo> exchangeTransactions,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CryptoExchangeName exchangeName,
        CancellationToken cancellationToken = default
    );

    Task<IReadOnlyCollection<ChartSpot>> CalculatePortfolioValueChartAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        ISystemClock systemClock,
        CancellationToken cancellationToken = default
    );

    /// <summary>
    /// Builds the per-year performance series for the given chart points, using the investment
    /// transactions to tell real gains apart from money added to or withdrawn from the portfolio.
    /// </summary>
    IReadOnlyCollection<YearlyPerformance> CalculateYearlyPerformance(
        IReadOnlyCollection<ChartSpot> spots
    );

    Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    );

    PortfolioSummaryInfo GetSummaryReport(FiatAmount currentBitcoinPrice);

    /// <summary>
    /// Builds the client-facing ledger: manual plus on-chain wallet transactions, with net metrics
    /// calculated from investment transactions only.
    /// </summary>
    PortfolioInfo GetPortfolioInfo();

    /// <summary>
    /// Updates the note of a manual or on-chain wallet transaction.
    /// </summary>
    IResult UpdateTransactionNote(TransactionId transactionId, string? note);

    Task<IResult> AddTransactionAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        TransactionType transactionType,
        DateTimeOffset timestamp,
        FiatAmount fiatAmount,
        BitcoinAmount bitcoinAmount,
        ITransactionSource transactionSource,
        CancellationToken cancellationToken = default,
        string? note = null
    );

    IResult RemoveTransaction(TransactionId transactionId);

    IResult RestoreTransaction(Transaction transaction);

    IResult RestoreTransactions(IEnumerable<Transaction> transactions);

    Task<IResult> ModifyTransactionAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        TransactionId transactionId,
        TransactionType newTransactionType,
        DateTimeOffset newTimestamp,
        FiatAmount newAmount,
        BitcoinAmount newBitcoinAmount,
        ITransactionSource? source,
        CancellationToken cancellationToken = default,
        string? note = null
    );

    IResult ConnectBitcoinWallet(
        BitcoinAddresses addresses,
        WalletName walletName,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        WatchOnlyDescriptor? descriptor = null,
        WalletIcon? brand = null
    );

    IResult DisconnectBitcoinWallet(BitcoinWalletId walletId);

    /// <summary>
    /// Renames a connected wallet and replaces its avatar without touching its history.
    /// </summary>
    IResult UpdateBitcoinWallet(
        BitcoinWalletId walletId,
        WalletName walletName,
        WalletAvatar avatar
    );

    Task<IResult<IPortfolio>> SyncBitcoinWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    );

    /// <summary>
    /// Applies already-fetched blockchain data to the wallet and marks the sync successful.
    /// </summary>
    Task<IResult<IPortfolio>> ApplyBitcoinWalletSyncAsync(
        BitcoinWalletId walletId,
        BitcoinWalletSyncData data,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        DateTimeOffset syncedAt,
        CancellationToken cancellationToken = default
    );

    /// <summary>Records a non-sensitive failure code on the wallet without touching history.</summary>
    IResult MarkBitcoinWalletSyncFailed(
        BitcoinWalletId walletId,
        DateTimeOffset failedAt,
        string failureCode
    );

    /// <summary>Queues an asynchronous retry of the wallet's on-chain import.</summary>
    IResult RequestBitcoinWalletSync(BitcoinWalletId walletId);

    /// <summary>Marks a wallet as syncing while its queued import runs.</summary>
    IResult MarkBitcoinWalletSyncStarted(BitcoinWalletId walletId, DateTimeOffset requestedAt);

    bool IsExchangeConnected(CryptoExchangeName exchangeName);
    
    IPortfolio ConnectExchange(CryptoExchangeName exchangeName);
    
    IResult DisconnectExchange(CryptoExchangeName exchangeName, bool removeTransactions = false);
    
    bool ChangeDisplayCurrency(FiatCurrency newDisplayCurrency);

    Task<IResult> RecalculateDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    );

    IResult ChangeTaxExemptionMinimumHoldingPeriod(int newHoldingPeriodInYears);
}
