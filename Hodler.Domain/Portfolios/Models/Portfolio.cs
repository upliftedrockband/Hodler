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
using BitcoinWalletsCollection = Hodler.Domain.Portfolios.Models.BitcoinWallets.BitcoinWallets;

namespace Hodler.Domain.Portfolios.Models;

public class Portfolio : AggregateRoot<Portfolio>, IPortfolio
{
    /// <summary>Sentinel value indicating gains are always taxable (no tax exemption).</summary>
    public const int AlwaysTaxableHoldingPeriod = -1;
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
                $"The tax exemption minimum holding period must be {AlwaysTaxableHoldingPeriod} (always taxable) or between 0 and {MaximumTaxExemptionMinimumHoldingPeriod} years."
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

        var transactionDates = exchangeTransactions
            .AsValueEnumerable()
            .Select(x => x.Timestamp.ToDate())
            .ToList();

        // One provider round trip per currency for the whole import instead of two
        // per transaction; a Kraken ledger can contain thousands of trades.
        var historicalPrices = await HistoricalBitcoinPrices.LoadAsync(
            historicalBitcoinPriceProvider,
            DisplayCurrency,
            transactionDates,
            cancellationToken
        );

        foreach (var exchangeTransaction in exchangeTransactions)
        {
            var transaction = Transaction.Create(
                Id,
                exchangeTransaction,
                historicalPrices,
                DisplayCurrency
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

        var investmentTransactions = GetInvestmentTransactions();

        if (investmentTransactions.Count == 0)
        {
            return
            [
                new ChartSpot(today.AddDays(-1), FiatAmount.Zero(DisplayCurrency)),
                new ChartSpot(today, FiatAmount.Zero(DisplayCurrency))
            ];
        }

        var startDate = investmentTransactions
            .AsValueEnumerable()
            .Select(x => x.Timestamp.ToDate())
            .Min();

        // When the first transaction is dated today there is only one day in the
        // interval. Add the previous day so the chart still renders a line that
        // starts from zero holdings.
        var chartStartDate = startDate < today ? startDate : today.AddDays(-1);

        var btcPriceOnDates = await historicalBitcoinPriceProvider
            .GetHistoricalPriceOfDateIntervalAsync(
                DisplayCurrency,
                chartStartDate,
                today,
                cancellationToken
            );

        var chartSpots = btcPriceOnDates
            .AsValueEnumerable()
            .Select(x => new ChartSpot(x.Key, CalculatePortfolioValueOnDate(x.Value, investmentTransactions)))
            .ToList();

        return chartSpots;
    }

    public IReadOnlyCollection<YearlyPerformance> CalculateYearlyPerformance(
        IReadOnlyCollection<ChartSpot> spots
    )
    {
        ArgumentNullException.ThrowIfNull(spots);

        return YearlyPerformance.FromSpots(spots);
    }

    public async Task<PortfolioSummaryInfo> GetSummaryReportAsync(
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    )
    {
        var summary = await new ManualTransactions(GetInvestmentTransactions()).GetSummaryReportAsync(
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
            summary.AverageCostInDisplayCurrency,
            summary.TaxFreeFiatAmount,
            summary.TaxFreeFiatAmountPercentage,
            Id
        );
    }

    public PortfolioSummaryInfo GetSummaryReport(FiatAmount currentBitcoinPrice)
    {
        var summary = new ManualTransactions(GetInvestmentTransactions())
            .GetSummaryReport(currentBitcoinPrice, DisplayCurrency, TaxExemptionMinimumHoldingPeriod);

        return new PortfolioSummaryInfo(
            summary.FiatNetInvested,
            summary.TotalBitcoin,
            summary.CurrentBitcoinPrice,
            summary.PortfolioValue,
            summary.FiatReturnOnInvestment,
            summary.FiatReturnOnInvestmentPercentage,
            summary.AverageCostInDisplayCurrency,
            summary.TaxFreeFiatAmount,
            summary.TaxFreeFiatAmountPercentage,
            Id
        );
    }


    /// <summary>
    /// Projects the whole ledger for clients: manual transactions plus every connected wallet's
    /// on-chain transactions, together with the net metrics calculated from the investment
    /// transactions only.
    /// </summary>
    /// <remarks>
    /// Wallet transactions are always part of <see cref="PortfolioInfo.Transactions"/> so users can
    /// see their on-chain history next to their manual bookkeeping. They are excluded from the net
    /// metrics unless the wallet opted into <see cref="BitcoinWallet.TreatTransactionsAsInvestments"/>,
    /// which keeps a BTC purchase on an exchange from being counted twice when the same coins are
    /// later imported through a connected wallet.
    /// </remarks>
    public PortfolioInfo GetPortfolioInfo()
    {
        // Wallet rows carry the name their import recorded. A rename must reach the ledger
        // too, so the source is rebuilt from the wallet's current name while projecting.
        var transactions = ManualTransactions
            .NonRemovedTransactions
            .Select(transaction => ToTransactionInfo(transaction))
            .Concat(BitcoinWallets.SelectMany(wallet =>
                wallet.Transactions.Select(transaction =>
                    ToTransactionInfo(
                        transaction,
                        TransactionSource.FromWallet(wallet.Id, wallet.WalletName.Value)
                    )
                )
            ))
            .OrderByDescending(transaction => transaction.Timestamp)
            .ToList();

        var investmentTransactions = GetInvestmentTransactions()
            .Where(transaction => transaction.Type is TransactionType.Buy or TransactionType.Sell)
            .ToList();
        var netBtc = investmentTransactions.Sum(transaction =>
            transaction.Type == TransactionType.Buy
                ? transaction.BtcAmount.Amount
                : -transaction.BtcAmount.Amount
        );

        var netFiatTransactions = investmentTransactions
            .Where(transaction => transaction.FiatAmountInDisplayCurrency.Amount > 0)
            .ToList();
        var netFiat = netFiatTransactions.Sum(transaction =>
            transaction.Type == TransactionType.Buy
                ? transaction.FiatAmountInDisplayCurrency.Amount
                : -transaction.FiatAmountInDisplayCurrency.Amount
        );
        var netFiatAmount = netFiatTransactions.Count == 0 || netFiat == 0
            ? null
            : new FiatAmount(
                netFiat,
                netFiatTransactions[0].FiatAmountInDisplayCurrency.FiatCurrency
            );

        return new PortfolioInfo(Id, transactions, netBtc, netFiatAmount);
    }

    /// <summary>
    /// Stores a note on a transaction without touching its immutable financial data.
    /// Supports both manual transactions and on-chain wallet transactions.
    /// </summary>
    public IResult UpdateTransactionNote(TransactionId transactionId, string? note)
    {
        ArgumentNullException.ThrowIfNull(transactionId);

        var manualTransaction = ManualTransactions
            .AsValueEnumerable()
            .FirstOrDefault(transaction => transaction.Id == transactionId);
        if (manualTransaction is not null)
        {
            if (manualTransaction.Note == note)
                return new SuccessResult();

            ManualTransactions = new ManualTransactions(
                ManualTransactions
                    .AsValueEnumerable()
                    .Select(transaction => transaction.Id == transactionId
                        ? transaction with { Note = note }
                        : transaction)
                    .ToList()
            );

            return new SuccessResult();
        }

        foreach (var wallet in BitcoinWallets)
        {
            var walletTransaction = wallet.Transactions
                .AsValueEnumerable()
                .FirstOrDefault(transaction => transaction.TransactionId == transactionId);
            if (walletTransaction is null)
                continue;

            if (walletTransaction.Note == note)
                return new SuccessResult();

            var updatedWallet = wallet.WithTransactions(
                wallet.Transactions
                    .AsValueEnumerable()
                    .Select(transaction => transaction.TransactionId == transactionId
                        ? transaction with { Note = note }
                        : transaction)
                    .ToList()
            );

            BitcoinWallets = new BitcoinWalletsCollection(
                BitcoinWallets
                    .AsValueEnumerable()
                    .Select(existing => existing.Id == wallet.Id ? updatedWallet : existing)
                    .ToList()
            );

            return new SuccessResult();
        }

        return new FailureResult(new TransactionDoesNotExistFailure(transactionId));
    }

    private static TransactionInfo ToTransactionInfo(
        Transaction transaction,
        ITransactionSource? source = null
    ) =>
        new(
            transaction.Id,
            transaction.Type,
            transaction.FiatAmountInDisplayCurrency,
            transaction.BtcAmount,
            transaction.MarketPriceInUsd,
            transaction.Timestamp,
            source ?? transaction.TransactionSource,
            transaction.Note
        );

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

        var restoredTransactions = ManualTransactions.ToList();
        var index = restoredTransactions.FindIndex(
            existing => CreateRestoreKey(existing).Equals(CreateRestoreKey(transaction))
        );

        if (index >= 0)
        {
            if (!restoredTransactions[index].IsRemoved)
                return new SuccessResult();

            restoredTransactions[index] = transaction with
            {
                IsRemoved = false
            };
            ManualTransactions = new ManualTransactions(restoredTransactions);
            return new SuccessResult();
        }

        ManualTransactions = new ManualTransactions(
            ManualTransactions.Append(transaction with
            {
                IsRemoved = false
            })
        );

        return new SuccessResult();
    }

    public IResult RestoreTransactions(IEnumerable<Transaction> transactions)
    {
        ArgumentNullException.ThrowIfNull(transactions);

        var restoredTransactions = ManualTransactions.ToList();
        var indexByKey = new Dictionary<RestoreKey, int>();
        for (var index = 0; index < restoredTransactions.Count; index++)
        {
            indexByKey[CreateRestoreKey(restoredTransactions[index])] = index;
        }

        var changed = false;

        foreach (var transaction in transactions)
        {
            ArgumentNullException.ThrowIfNull(transaction);

            var key = CreateRestoreKey(transaction);
            if (indexByKey.TryGetValue(key, out var existingIndex))
            {
                if (!restoredTransactions[existingIndex].IsRemoved)
                    continue;

                restoredTransactions[existingIndex] = transaction with
                {
                    IsRemoved = false
                };
                changed = true;
                continue;
            }

            var restored = transaction with
            {
                IsRemoved = false
            };
            indexByKey[key] = restoredTransactions.Count;
            restoredTransactions.Add(restored);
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

    /// <summary>
    /// Adds a wallet and enqueues <see cref="BitcoinWalletConnected"/>. The
    /// potentially long-running history import runs through the outbox after the
    /// command transaction commits.
    /// </summary>
    public IResult ConnectBitcoinWallet(
        BitcoinAddresses addresses,
        WalletName walletName,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        WatchOnlyDescriptor? descriptor = null,
        WalletIcon? brand = null
    )
    {
        ArgumentNullException.ThrowIfNull(addresses);
        ArgumentNullException.ThrowIfNull(walletName);

        var descriptorAddress = descriptor is null
            ? null
            : new BitcoinAddress(descriptor.PrimaryAddress);

        var duplicateAddress = descriptorAddress is not null
            ? (BitcoinWallets.AlreadyConnected(descriptorAddress) ? descriptorAddress : null)
            : addresses.FirstOrDefault(BitcoinWallets.AlreadyConnected);

        if (duplicateAddress is not null)
            return new FailureResult(new BitcoinWalletAlreadyExistsFailure(duplicateAddress));

        var newWallet = BitcoinWallet
            .Create(
                Id,
                addresses,
                walletName,
                avatar,
                treatTransactionsAsInvestments,
                descriptor,
                brand
            )
            .WithSyncRequested(DateTimeOffset.UtcNow);

        BitcoinWallets = new BitcoinWalletsCollection(
            BitcoinWallets.Append(newWallet).ToList()
        );

        EnqueueDomainEvent(new BitcoinWalletConnected(Id, newWallet.Id));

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

    /// <summary>
    /// Renames a connected wallet and replaces its avatar. The addresses, imported history and
    /// investment flag are untouched; the ledger projection reads the wallet's current name.
    /// </summary>
    public IResult UpdateBitcoinWallet(
        BitcoinWalletId walletId,
        WalletName walletName,
        WalletAvatar avatar
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(walletName);
        ArgumentNullException.ThrowIfNull(avatar);

        if (!BitcoinWallets.AlreadyConnected(walletId))
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(walletId));

        BitcoinWallets = new BitcoinWalletsCollection(
            BitcoinWallets
                .AsValueEnumerable()
                .Select(wallet => wallet.Id == walletId ? wallet.WithIdentity(walletName, avatar) : wallet)
                .ToList()
        );

        return new SuccessResult();
    }

    public async Task<IResult<IPortfolio>> SyncBitcoinWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(blockchainService);
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);

        var wallet = BitcoinWallets.FindById(walletId);

        if (wallet is null)
            return new FailureResult<IPortfolio>(
                new BitcoinWalletIsNotConnectedFailure(walletId)
            );

        var fetchResult = await wallet.FetchSyncDataAsync(blockchainService, cancellationToken);

        if (!fetchResult.IsSuccess)
            return new FailureResult<IPortfolio>(fetchResult.Failures);

        return await ApplyBitcoinWalletSyncAsync(
            walletId,
            fetchResult.Value,
            historicalBitcoinPriceProvider,
            DateTimeOffset.UtcNow,
            cancellationToken
        );
    }

    public async Task<IResult<IPortfolio>> ApplyBitcoinWalletSyncAsync(
        BitcoinWalletId walletId,
        BitcoinWalletSyncData data,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        DateTimeOffset syncedAt,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(data);
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);

        if (!BitcoinWallets.AlreadyConnected(walletId))
            return new FailureResult<IPortfolio>(
                new BitcoinWalletIsNotConnectedFailure(walletId)
            );

        BitcoinWallets = BitcoinWallets.ApplySync(walletId, data, syncedAt);
        await AlignWalletDisplayCurrencyAsync(historicalBitcoinPriceProvider, cancellationToken);

        return new SuccessResult<IPortfolio>(this);
    }

    public IResult MarkBitcoinWalletSyncFailed(
        BitcoinWalletId walletId,
        DateTimeOffset failedAt,
        string failureCode
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);

        if (!BitcoinWallets.AlreadyConnected(walletId))
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(walletId));

        BitcoinWallets = BitcoinWallets.WithSyncFailure(walletId, failedAt, failureCode);
        return new SuccessResult();
    }

    public IResult RequestBitcoinWalletSync(BitcoinWalletId walletId)
    {
        ArgumentNullException.ThrowIfNull(walletId);

        var wallet = BitcoinWallets.FindById(walletId);
        if (wallet is null)
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(walletId));

        // The sync endpoint is idempotent while a request is pending, so double taps or two
        // devices cannot queue duplicate imports for the same wallet.
        if (wallet.SyncRequestedAt is not null)
            return new SuccessResult();

        var result = MarkBitcoinWalletSyncStarted(walletId, DateTimeOffset.UtcNow);
        if (!result.IsSuccess)
            return result;

        EnqueueDomainEvent(new BitcoinWalletSyncRequested(Id, walletId));
        return new SuccessResult();
    }

    public IResult MarkBitcoinWalletSyncStarted(
        BitcoinWalletId walletId,
        DateTimeOffset requestedAt
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);

        if (!BitcoinWallets.AlreadyConnected(walletId))
            return new FailureResult(new BitcoinWalletIsNotConnectedFailure(walletId));

        BitcoinWallets = BitcoinWallets.WithSyncRequested(walletId, requestedAt);
        return new SuccessResult();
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

    /// <summary>
    /// Switches the portfolio display currency. Re-valuing the existing transactions is handled
    /// asynchronously by <see cref="PortfolioDisplayCurrencyChanged"/>.
    /// </summary>
    /// <returns><c>true</c> when the display currency changed.</returns>
    public bool ChangeDisplayCurrency(FiatCurrency newDisplayCurrency)
    {
        ArgumentNullException.ThrowIfNull(newDisplayCurrency);

        if (newDisplayCurrency.Id == DisplayCurrency.Id)
            return false;

        DisplayCurrency = newDisplayCurrency;
        EnqueueDomainEvent(new PortfolioDisplayCurrencyChanged(Id, newDisplayCurrency));

        return true;
    }

    /// <summary>
    /// Re-values the manual and blockchain transactions of this aggregate in the current
    /// <see cref="DisplayCurrency"/>. This calls an external price provider for the whole
    /// transaction period, so it is meant to run asynchronously off the
    /// <see cref="PortfolioDisplayCurrencyChanged"/> event.
    /// </summary>
    /// <returns>
    /// <see cref="SuccessResult"/> when at least one transaction was re-valued and the aggregate
    /// therefore needs to be stored; a <see cref="NoTransactionsToRecalculateFailure"/> when there
    /// was nothing to re-value, so callers can skip persisting.
    /// </returns>
    public async Task<IResult> RecalculateDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);

        var hasManualTransactions = ManualTransactions.NonRemovedTransactions.Count > 0;
        var hasBlockchainTransactions = BitcoinWallets.Any(wallet => wallet.Transactions.Count > 0);

        if (!hasManualTransactions && !hasBlockchainTransactions)
            return new FailureResult(new NoTransactionsToRecalculateFailure(Id));

        var manualTransactionsBefore = ManualTransactions;
        var bitcoinWalletsBefore = BitcoinWallets;

        ManualTransactions = await ManualTransactions
            .ChangeDisplayCurrencyAsync(historicalBitcoinPriceProvider, DisplayCurrency, cancellationToken);
        BitcoinWallets = await BitcoinWallets
            .ChangeDisplayCurrencyAsync(historicalBitcoinPriceProvider, DisplayCurrency, cancellationToken);

        var changed = !ReferenceEquals(manualTransactionsBefore, ManualTransactions)
                      || !ReferenceEquals(bitcoinWalletsBefore, BitcoinWallets);

        return changed
            ? new SuccessResult()
            : new FailureResult(new NoTransactionsToRecalculateFailure(Id));
    }

    private async Task AlignWalletDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CancellationToken cancellationToken
    )
    {
        if (DisplayCurrency.IsUsDollar())
            return;

        var walletsBefore = BitcoinWallets;
        var revaluedWallets = await BitcoinWallets
            .ChangeDisplayCurrencyAsync(historicalBitcoinPriceProvider, DisplayCurrency, cancellationToken);

        if (!ReferenceEquals(walletsBefore, revaluedWallets))
            BitcoinWallets = revaluedWallets;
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

    private IReadOnlyCollection<Transaction> GetInvestmentTransactions()
    {
        var transactions = new List<Transaction>(ManualTransactions.NonRemovedTransactions);
        transactions.AddRange(GetWalletInvestmentTransactions());
        return transactions;
    }

    /// <summary>
    /// Projects the wallets that opted into treating transactions as investments into investment
    /// transactions: received becomes buy, sent becomes sell.
    /// </summary>
    /// <remarks>
    /// A complete import is reconciled against the balance in
    /// <see cref="IBitcoinWallet.SyncAsync"/>, so its flows explain the balance exactly. Very busy
    /// addresses are imported with a bounded window of their newest transactions; for those the
    /// older net is the on-chain difference between the balance and the imported flows, and is
    /// projected as a single carried position so holdings still match the chain.
    /// </remarks>
    private IEnumerable<Transaction> GetWalletInvestmentTransactions()
    {
        var wallets = BitcoinWallets
            .Where(wallet => wallet.TreatTransactionsAsInvestments)
            .ToList();

        foreach (var wallet in wallets)
        {
            var investmentTransactions = wallet.Transactions
                .Where(transaction => transaction.Type is TransactionType.Received or TransactionType.Sent)
                .OrderBy(transaction => transaction.Timestamp)
                .ToList();

            var carriedPosition = CreateCarriedPosition(wallet, investmentTransactions);
            if (carriedPosition is not null)
                yield return carriedPosition;

            foreach (var transaction in investmentTransactions)
            {
                yield return transaction with
                {
                    Type = transaction.Type == TransactionType.Received
                        ? TransactionType.Buy
                        : TransactionType.Sell
                };
            }
        }
    }

    private Transaction? CreateCarriedPosition(
        IBitcoinWallet wallet,
        IReadOnlyCollection<BlockchainTransaction> knownTransactions
    )
    {
        var knownNetBitcoin = knownTransactions.Sum(transaction =>
            transaction.Type == TransactionType.Received
                ? transaction.BtcAmount.Amount
                : -transaction.BtcAmount.Amount
        );

        // Everything the bounded import could not fetch. On a complete import this is zero,
        // because the sync refuses to store a history that does not add up to the balance.
        var carriedBitcoin = wallet.Balance.Amount - knownNetBitcoin;

        if (carriedBitcoin <= 0)
            return null;

        var referenceTransaction = knownTransactions.FirstOrDefault();
        var marketPriceInUsd = referenceTransaction?.MarketPriceInUsd ?? FiatAmount.ZeroUsDollars;
        var displayUnitPrice = GetDisplayUnitPrice(referenceTransaction);

        // Held before the earliest imported transaction so the chart shows the position as
        // already existing instead of appearing out of nowhere.
        var timestamp = (referenceTransaction?.Timestamp ?? wallet.ConnectedDate).AddDays(-1);

        return new Transaction(
            Id,
            CreateCarriedPositionId(wallet),
            TransactionType.Buy,
            new FiatAmount(carriedBitcoin * marketPriceInUsd.Amount, FiatCurrency.UsDollar),
            new BitcoinAmount(carriedBitcoin),
            timestamp,
            new FiatAmount(marketPriceInUsd.Amount, FiatCurrency.UsDollar),
            TransactionSource.FromWallet(wallet.Id, wallet.WalletName.Value),
            new FiatAmount(carriedBitcoin * displayUnitPrice, DisplayCurrency),
            Note: "Aggregated net of older on-chain transactions that were not imported individually."
        );
    }

    private static decimal GetDisplayUnitPrice(BlockchainTransaction? referenceTransaction)
    {
        if (referenceTransaction is null || referenceTransaction.BtcAmount.Amount == 0)
            return 0m;

        return referenceTransaction.FiatAmountInDisplayCurrency.Amount
               / referenceTransaction.BtcAmount.Amount;
    }

    /// <summary>
    /// Stable identifier so repeated calculations keep the same transaction identity.
    /// </summary>
    private static TransactionId CreateCarriedPositionId(IBitcoinWallet wallet) =>
        new(
            new Guid(
                System.Security.Cryptography.SHA256.HashData(
                    System.Text.Encoding.UTF8.GetBytes($"wallet-carried-position:{wallet.Id.Value}")
                ).AsSpan(0, 16)
            )
        );

    private static FiatAmount CalculatePortfolioValueOnDate(
        IBitcoinPrice btcPriceOnDate,
        IReadOnlyCollection<Transaction> transactions
    )
    {
        var transactionsTillDate = transactions
            .AsValueEnumerable()
            .Where(x => x.Timestamp.ToDate() <= btcPriceOnDate.Date)
            .OrderBy(x => x.Timestamp)
            .ToList();

        if (transactionsTillDate.Count == 0)
            return new FiatAmount(0, btcPriceOnDate.Currency);

        // Only buys add and sells subtract, matching ManualTransactions.NetBitcoinAmount. Other types
        // (received/sent/unknown) are not part of the net invested position.
        var netBtcOnDate = transactionsTillDate
            .Sum(x => x.Type switch
            {
                TransactionType.Buy => x.BtcAmount.Amount,
                TransactionType.Sell => -x.BtcAmount.Amount,
                _ => 0m
            });

        return new FiatAmount(netBtcOnDate * btcPriceOnDate.Price, btcPriceOnDate.Currency);
    }

    private readonly record struct RestoreKey(
        DateTimeOffset Timestamp,
        FiatAmount FiatAmountInUsd,
        decimal BtcAmount,
        TransactionType Type,
        TransactionSourceType SourceType,
        string? SourceIdentifier,
        string? SourceName
    );

    private static RestoreKey CreateRestoreKey(Transaction transaction) =>
        new(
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
