using Corz.Extensions.DateTime;
using Corz.Extensions.Enumeration;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Aggregate;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Internal;
using ZLinq;

namespace Hodler.Domain.Portfolios.Models;

public class Portfolio : AggregateRoot<Portfolio>, IPortfolio
{
    /// <summary>Sentinel value indicating gains are always taxable (no tax exemption).</summary>
    public const int AlwaysTaxableHoldingPeriod = -1;

    public const int MinimumTaxExemptionMinimumHoldingPeriod = 0;
    public const int MaximumTaxExemptionMinimumHoldingPeriod = 10;
    public const int DefaultTaxExemptionMinimumHoldingPeriod = 1;

    public Portfolio(
        PortfolioId portfolioId,
        IManualTransactions manualTransactions,
        UserId userId,
        FiatCurrency? displayCurrency = null,
        IBitcoinWallets? bitcoinWallets = null,
        IConnectedExchanges? connectedExchanges = null,
        int taxExemptionMinimumHoldingPeriod = DefaultTaxExemptionMinimumHoldingPeriod
    )
    {
        ArgumentNullException.ThrowIfNull(manualTransactions);
        ArgumentNullException.ThrowIfNull(userId);

        if (taxExemptionMinimumHoldingPeriod is < AlwaysTaxableHoldingPeriod
            or > MaximumTaxExemptionMinimumHoldingPeriod)
        {
            throw new ArgumentOutOfRangeException(
                nameof(taxExemptionMinimumHoldingPeriod),
                taxExemptionMinimumHoldingPeriod,
                $"The tax exemption minimum holding period must be {AlwaysTaxableHoldingPeriod} (always taxable) or between {MinimumTaxExemptionMinimumHoldingPeriod} and {MaximumTaxExemptionMinimumHoldingPeriod} years."
            );
        }

        ManualTransactions = manualTransactions;
        BitcoinWallets = bitcoinWallets ?? new BitcoinWallets.BitcoinWallets([]);
        ConnectedExchanges = connectedExchanges ?? new ConnectedExchanges.ConnectedExchanges([]);
        DisplayCurrency = displayCurrency ?? FiatCurrency.UsDollar;
        TaxExemptionMinimumHoldingPeriod = taxExemptionMinimumHoldingPeriod;
        UserId = userId;
        Id = portfolioId;
    }

    public PortfolioId Id { get; }
    public UserId UserId { get; }
    public IManualTransactions ManualTransactions { get; private set; }
    public IBitcoinWallets BitcoinWallets { get; private set; }
    public IConnectedExchanges ConnectedExchanges { get; private set; }
    public FiatCurrency DisplayCurrency { get; private set; }

    /// <summary>
    /// The minimum number of years a Bitcoin holding must be kept before selling it is considered tax-exempt.
    /// A value of <c>0</c> means there is no minimum holding period, so all gains are always tax-exempt.
    /// A value of <see cref="AlwaysTaxableHoldingPeriod"/> (<c>-1</c>) means gains are always taxable.
    /// </summary>
    public int TaxExemptionMinimumHoldingPeriod { get; private set; }


    public async Task<SyncResult<IPortfolio>> SyncTransactionsFromExchangeAsync(
        IReadOnlyCollection<TransactionInfo> exchangeTransactions,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CryptoExchangeName exchangeName,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(exchangeTransactions);
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);

        if (exchangeTransactions.Count == 0)
        {
            return new SyncResult<IPortfolio>(false, this);
        }

        if (!ConnectedExchanges.IsConnected(exchangeName))
        {
            ConnectedExchanges = ConnectedExchanges.ConnectExchange(Id, exchangeName);
        }

        var transactions = new List<Transaction>();

        foreach (var exchangeTransaction in exchangeTransactions)
        {
            var transaction = await Transaction.CreateAsync(
                Id,
                exchangeTransaction,
                historicalBitcoinPriceProvider,
                DisplayCurrency,
                cancellationToken
            );

            transactions.Add(transaction);
        }

        var syncResult = ManualTransactions.Sync(transactions);
        ManualTransactions = syncResult.CurrentState;
        ConnectedExchanges = ConnectedExchanges.UpdateLastSynced(exchangeName, DateTimeOffset.UtcNow);

        return new SyncResult<IPortfolio>(syncResult.Changed, this);
    }

    public async Task<IReadOnlyCollection<ChartSpot>> CalculatePortfolioValueChartAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        ISystemClock systemClock,
        CancellationToken cancellationToken = default
    )
    {
        var today = systemClock.UtcNow.ToDate();

        if (ManualTransactions.IsNullOrEmpty()
            || ManualTransactions.NonRemovedTransactions.IsNullOrEmpty())
        {
            return
            [
                new ChartSpot(today.AddDays(-1), FiatAmount.Zero(DisplayCurrency)),
                new ChartSpot(today, FiatAmount.Zero(DisplayCurrency))
            ];
        }

        var startDate = ManualTransactions.NonRemovedTransactions
            .AsValueEnumerable()
            .Select(x => x.Timestamp.ToDate())
            .Min();

        var btcPriceOnDates = await historicalBitcoinPriceProvider
            .GetHistoricalPriceOfDateIntervalAsync(DisplayCurrency, startDate, today, cancellationToken);

        var chartSpots = btcPriceOnDates
            .AsValueEnumerable()
            .Select(x => new ChartSpot(x.Key, CalculatePortfolioValueOnDateAsync(x.Value)))
            .ToList();

        return chartSpots;
    }

    public async Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    )
    {
        var summary = await ManualTransactions.GetSummaryReportAsync(
            currentBitcoinPriceProvider,
            DisplayCurrency,
            TaxExemptionMinimumHoldingPeriod,
            cancellationToken
        );

        return new PortfolioSummaryInfo(
            summary.FiatNetInvested,
            summary.TotalBitcoin,
            summary.CurrentBitcoinPrice,
            summary.PortfolioValue,
            summary.FiatReturnOnInvestment,
            summary.FiatReturnOnInvestmentPercentage,
            summary.AverageBitcoinPriceInUsd,
            summary.TaxFreeFiatReturnOnInvestment,
            summary.TaxFreeFiatReturnOnInvestmentPercentage,
            Id
        );
    }

    public PortfolioSummaryInfo GetSummaryReport(FiatAmount currentBitcoinPrice)
    {
        var summary = ManualTransactions.GetSummaryReport(currentBitcoinPrice, DisplayCurrency, TaxExemptionMinimumHoldingPeriod);

        return new PortfolioSummaryInfo(
            summary.FiatNetInvested,
            summary.TotalBitcoin,
            summary.CurrentBitcoinPrice,
            summary.PortfolioValue,
            summary.FiatReturnOnInvestment,
            summary.FiatReturnOnInvestmentPercentage,
            summary.AverageBitcoinPriceInUsd,
            summary.TaxFreeFiatReturnOnInvestment,
            summary.TaxFreeFiatReturnOnInvestmentPercentage,
            Id
        );
    }


    public async Task<IResult> AddTransactionAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        TransactionType transactionType,
        DateTimeOffset timestamp,
        FiatAmount fiatAmount,
        BitcoinAmount bitcoinAmount,
        ITransactionSource transactionSource,
        CancellationToken cancellationToken = default,
        string? note = null
    )
    {
        var newTransaction = await Transaction.CreateAsync(
            Id,
            transactionType,
            fiatAmount,
            bitcoinAmount,
            timestamp,
            transactionSource,
            historicalBitcoinPriceProvider,
            DisplayCurrency,
            cancellationToken,
            note: note
        );

        if (ManualTransactions.AlreadyExists(newTransaction))
            return new FailureResult(new TransactionAlreadyExistsFailure(newTransaction));

        ManualTransactions = new ManualTransactions(ManualTransactions.Append(newTransaction));

        return new SuccessResult();
    }

    public IResult RemoveTransaction(TransactionId transactionId)
    {
        var transaction = ManualTransactions
            .AsValueEnumerable()
            .FirstOrDefault(x => x.Id == transactionId);

        if (transaction is null)
            return new SuccessResult();

        ManualTransactions = ManualTransactions.MarkAsRemoved(transactionId);

        return new SuccessResult();
    }

    public IResult RestoreTransaction(Transaction transaction)
    {
        ArgumentNullException.ThrowIfNull(transaction);

        if (ManualTransactions.AlreadyExists(transaction))
            return new SuccessResult();

        ManualTransactions = new ManualTransactions(ManualTransactions.Append(transaction));

        return new SuccessResult();
    }

    public IResult RestoreTransactions(IEnumerable<Transaction> transactions)
    {
        ArgumentNullException.ThrowIfNull(transactions);

        var restoredTransactions = ManualTransactions.ToList();
        var existingTransactions = restoredTransactions
            .Select(CreateRestoreKey)
            .ToHashSet();
        var changed = false;

        foreach (var transaction in transactions)
        {
            ArgumentNullException.ThrowIfNull(transaction);

            if (!existingTransactions.Add(CreateRestoreKey(transaction)))
                continue;

            restoredTransactions.Add(transaction);
            changed = true;
        }

        if (!changed)
            return new SuccessResult();

        ManualTransactions = new ManualTransactions(restoredTransactions);

        return new SuccessResult();
    }

    public async Task<IResult> ModifyTransactionAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        TransactionId transactionId,
        TransactionType newTransactionType,
        DateTimeOffset newTimestamp,
        FiatAmount newAmount,
        BitcoinAmount newBitcoinAmount,
        ITransactionSource? source,
        CancellationToken cancellationToken = default,
        string? note = null
    )
    {
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);
        ArgumentNullException.ThrowIfNull(transactionId);

        var transaction = ManualTransactions
            .AsValueEnumerable()
            .FirstOrDefault(x => x.Id == transactionId);

        if (transaction is null)
            return new FailureResult(new TransactionDoesNotExistFailure(transactionId));

        var isSameTransaction = transaction.Type == newTransactionType
                                && transaction.Timestamp == newTimestamp
                                && transaction.FiatAmountInUsd == newAmount
                                && transaction.BtcAmount == newBitcoinAmount
                                && (source == null || transaction.TransactionSource.Is(source))
                                && transaction.Note == note;

        if (isSameTransaction)
        {
            return new SuccessResult();
        }

        // Get USD market price for the (possibly new) date
        var marketPriceInUsd = transaction.MarketPriceInUsd;
        FiatAmount fiatAmountInDisplayCurrency;

        var dateChanged = newTimestamp.ToDate() != transaction.Timestamp.ToDate();

        // Recalculate USD market price if date changed
        if (dateChanged)
        {
            var usdPrice = await historicalBitcoinPriceProvider
                .GetHistoricalPriceOnDateAsync(FiatCurrency.UsDollar, newTimestamp.ToDate(), cancellationToken);
            marketPriceInUsd = usdPrice.Price;
        }

        // Normalize fiat amount to USD
        var fiatAmountInUsd = newAmount.IsInCurrency(FiatCurrency.UsDollar)
            ? newAmount
            : new FiatAmount(newBitcoinAmount * marketPriceInUsd.Amount, FiatCurrency.UsDollar);

        // Calculate display currency amount
        if (DisplayCurrency.IsUsDollar())
        {
            fiatAmountInDisplayCurrency = fiatAmountInUsd;
        }
        else if (newAmount.IsInCurrency(DisplayCurrency))
        {
            fiatAmountInDisplayCurrency = newAmount;
        }
        else
        {
            var displayPrice = await historicalBitcoinPriceProvider.GetHistoricalPriceOnDateAsync(
                DisplayCurrency,
                newTimestamp.ToDate(),
                cancellationToken
            );

            fiatAmountInDisplayCurrency = new FiatAmount(newBitcoinAmount * displayPrice.Price.Amount, DisplayCurrency);
        }

        var newTransaction = transaction with
        {
            Type = newTransactionType,
            FiatAmountInUsd = fiatAmountInUsd,
            BtcAmount = newBitcoinAmount,
            Timestamp = newTimestamp,
            MarketPriceInUsd = marketPriceInUsd,
            TransactionSource = source ?? transaction.TransactionSource,
            FiatAmountInDisplayCurrency = fiatAmountInDisplayCurrency,
            Note = note ?? transaction.Note
        };

        if (ManualTransactions.AlreadyExists(newTransaction))
            return new FailureResult(new TransactionAlreadyExistsFailure(newTransaction));

        ManualTransactions = new ManualTransactions(
            ManualTransactions
                .MarkAsRemoved(transactionId)
                .Append(newTransaction)
        );

        return new SuccessResult();
    }

    public async Task<IResult> ConnectBitcoinWallet(
        BitcoinAddress address,
        WalletName walletName,
        IBitcoinBlockchainService blockchainService,
        WalletAvatar? avatar = null,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(address);
        ArgumentNullException.ThrowIfNull(walletName);

        if (BitcoinWallets.AlreadyConnected(address))
            return new FailureResult(new BitcoinWalletAlreadyExistsFailure(address));

        BitcoinWallets = await BitcoinWallets.ConnectWalletAsync(
            Id,
            address,
            walletName,
            blockchainService,
            avatar,
            cancellationToken
        );

        return new SuccessResult();
    }


    public IResult DisconnectBitcoinWallet(BitcoinWalletId walletId)
    {
        ArgumentNullException.ThrowIfNull(walletId);

        if (!BitcoinWallets.AlreadyConnected(walletId))
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(walletId));

        BitcoinWallets = BitcoinWallets.Disconnect(walletId);

        return new SuccessResult();
    }

    public async Task<SyncResult<IPortfolio>> SyncBitcoinWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(blockchainService);

        var wallet = BitcoinWallets.FindById(walletId);

        if (wallet == null)
            return new SyncResult<IPortfolio>(false, this);

        try
        {
            var syncResult = await BitcoinWallets.SyncWalletAsync(walletId, blockchainService, cancellationToken);

            if (!syncResult.Changed)
            {
                return new SyncResult<IPortfolio>(false, this);
            }

            BitcoinWallets = syncResult.CurrentState;
            return new SyncResult<IPortfolio>(true, this);
        }
        catch (Exception)
        {
            return new SyncResult<IPortfolio>(false, this);
        }
    }

    public bool IsExchangeConnected(CryptoExchangeName exchangeName) => ConnectedExchanges.IsConnected(exchangeName);

    public IPortfolio ConnectExchange(CryptoExchangeName exchangeName) =>
        new Portfolio(
            Id,
            ManualTransactions,
            UserId,
            DisplayCurrency,
            BitcoinWallets,
            ConnectedExchanges.ConnectExchange(Id, exchangeName),
            TaxExemptionMinimumHoldingPeriod
        );

    public IResult DisconnectExchange(CryptoExchangeName exchangeName, bool removeTransactions = false)
    {
        if (ConnectedExchanges.IsConnected(exchangeName))
        {
            ConnectedExchanges = ConnectedExchanges.DisconnectExchange(exchangeName);
        }

        if (!removeTransactions)
            return new SuccessResult();

        var transactionIdsToRemove = ManualTransactions
            .Where(t => t.TransactionSource.IsCryptoExchange(exchangeName))
            .Select(t => t.Id)
            .ToList();

        if (transactionIdsToRemove.Count > 0)
        {
            ManualTransactions = ManualTransactions.Remove(transactionIdsToRemove);
        }

        return new SuccessResult();
    }

    public bool ChangeDisplayCurrency(FiatCurrency newDisplayCurrency)
    {
        ArgumentNullException.ThrowIfNull(newDisplayCurrency);

        if (newDisplayCurrency.Id == DisplayCurrency.Id)
            return false;

        DisplayCurrency = newDisplayCurrency;
        EnqueueDomainEvent(new PortfolioDisplayCurrencyChanged(Id, newDisplayCurrency));

        return true;
    }

    public IResult ChangeTaxExemptionMinimumHoldingPeriod(int newHoldingPeriodInYears)
    {
        if (newHoldingPeriodInYears is < AlwaysTaxableHoldingPeriod
            or > MaximumTaxExemptionMinimumHoldingPeriod)
        {
            return new FailureResult(new InvalidTaxExemptionPeriodFailure(newHoldingPeriodInYears));
        }

        if (newHoldingPeriodInYears == TaxExemptionMinimumHoldingPeriod)
            return new SuccessResult();

        TaxExemptionMinimumHoldingPeriod = newHoldingPeriodInYears;

        return new SuccessResult();
    }

    private FiatAmount CalculatePortfolioValueOnDateAsync(IBitcoinPrice btcPriceOnDate)
    {
        var transactionsTillDate = ManualTransactions.NonRemovedTransactions
            .AsValueEnumerable()
            .Where(x => x.Timestamp.ToDate() <= btcPriceOnDate.Date)
            .OrderBy(x => x.Timestamp)
            .ToList();

        if (transactionsTillDate.Count == 0)
            return new FiatAmount(0, btcPriceOnDate.Currency);

        var netBtcOnDate = transactionsTillDate
            .Sum(x => x.Type == TransactionType.Buy ? x.BtcAmount : -x.BtcAmount);

        return new FiatAmount(netBtcOnDate * btcPriceOnDate.Price, btcPriceOnDate.Currency);
    }

    private static (
        DateTimeOffset Timestamp,
        FiatAmount FiatAmountInUsd,
        decimal BtcAmount,
        TransactionType Type,
        TransactionSourceType SourceType,
        string? SourceIdentifier,
        string? SourceName
    ) CreateRestoreKey(Transaction transaction) =>
        (
            transaction.Timestamp,
            transaction.FiatAmountInUsd,
            transaction.BtcAmount.Amount,
            transaction.Type,
            transaction.TransactionSource.Type,
            transaction.TransactionSource.Identifier,
            transaction.TransactionSource.Name
        );

    public static IPortfolio CreateNew(UserId userId)
    {
        ArgumentNullException.ThrowIfNull(userId);

        return new Portfolio(
            new PortfolioId(Guid.NewGuid()),
            new ManualTransactions([]),
            userId
        );
    }
}
