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

    Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    );

    PortfolioSummaryInfo GetSummaryReport(FiatAmount currentBitcoinPrice);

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

    Task<IResult> ConnectBitcoinWallet(
        BitcoinAddress address,
        WalletName walletName,
        IBitcoinBlockchainService blockchainService,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        CancellationToken cancellationToken = default
    );

    IResult DisconnectBitcoinWallet(BitcoinWalletId walletId);

    Task<SyncResult<IPortfolio>> SyncBitcoinWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    );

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
