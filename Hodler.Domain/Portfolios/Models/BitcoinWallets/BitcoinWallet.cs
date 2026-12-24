using Corz.Extensions.DateTime;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public class BitcoinWallet : IBitcoinWallet
{
    public BitcoinWallet(
        BitcoinWalletId id,
        PortfolioId portfolioId,
        BitcoinAddresses addresses,
        WalletName walletName,
        BlockchainNetwork network,
        DateTimeOffset connectedDate,
        BitcoinAmount balance,
        IReadOnlyCollection<BlockchainTransaction> transactions,
        DateTimeOffset? lastSynced = null,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        WatchOnlyDescriptor? descriptor = null,
        WalletIcon? brand = null,
        DateTimeOffset? lastSyncFailedAt = null,
        string? lastSyncFailureCode = null,
        DateTimeOffset? syncRequestedAt = null
    )
    {
        ArgumentNullException.ThrowIfNull(id);
        ArgumentNullException.ThrowIfNull(portfolioId);
        ArgumentNullException.ThrowIfNull(addresses);
        ArgumentNullException.ThrowIfNull(walletName);
        ArgumentNullException.ThrowIfNull(network);
        ArgumentNullException.ThrowIfNull(balance);

        Id = id;
        PortfolioId = portfolioId;
        Addresses = addresses;
        WalletName = walletName;
        Network = network;
        ConnectedDate = connectedDate;
        Balance = balance;
        Transactions = transactions;
        LastSynced = lastSynced;
        Avatar = avatar ?? new WalletAvatar();
        TreatTransactionsAsInvestments = treatTransactionsAsInvestments;
        Descriptor = descriptor;
        // The brand mark is captured the first time the wallet is created, when the client sends
        // it as the initial avatar, and survives later custom avatars.
        Brand = brand;
        LastSyncFailedAt = lastSyncFailedAt;
        LastSyncFailureCode = lastSyncFailureCode;
        SyncRequestedAt = syncRequestedAt;
    }

    public BitcoinWalletId Id { get; }
    public PortfolioId PortfolioId { get; }
    public BitcoinAddresses Addresses { get; }
    public WalletName WalletName { get; }
    public BlockchainNetwork Network { get; }
    public DateTimeOffset ConnectedDate { get; }
    public DateTimeOffset? LastSynced { get; }

    /// <summary>
    /// When the most recent sync attempt failed. Compared with <see cref="LastSynced"/> to
    /// derive <see cref="SyncStatus"/>.
    /// </summary>
    public DateTimeOffset? LastSyncFailedAt { get; }

    /// <summary>
    /// Non-sensitive failure code of the most recent failed attempt (see
    /// <see cref="BitcoinWalletSyncFailureCodes"/>).
    /// </summary>
    public string? LastSyncFailureCode { get; }

    /// <summary>
    /// When a sync was requested and has not produced a result yet. While set, the wallet shows
    /// Syncing even if the previous attempt failed.
    /// </summary>
    public DateTimeOffset? SyncRequestedAt { get; }

    public BitcoinWalletSyncStatus SyncStatus =>
        SyncRequestedAt is not null
            ? BitcoinWalletSyncStatus.Syncing
            : LastSyncFailedAt is not null
                && (LastSynced is null || LastSyncFailedAt > LastSynced)
                ? BitcoinWalletSyncStatus.Failed
                : LastSynced is not null
                    ? BitcoinWalletSyncStatus.Synced
                    : BitcoinWalletSyncStatus.Syncing;

    public BitcoinAmount Balance { get; }
    public IReadOnlyCollection<BlockchainTransaction> Transactions { get; }
    public WalletAvatar Avatar { get; }
    public bool TreatTransactionsAsInvestments { get; }

    /// <summary>
    /// The watch-only descriptor or extended public key the wallet was imported from, when it
    /// was not connected by entering individual addresses.
    /// </summary>
    public WatchOnlyDescriptor? Descriptor { get; }

    /// <summary>
    /// The wallet brand's mark, captured when the wallet was connected. It is kept even after the
    /// user replaces the avatar, so the original logo can be restored from the avatar picker.
    /// </summary>
    public WalletIcon? Brand { get; }

    public async Task<IResult<IBitcoinWallet>> SyncAsync(
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
        var fetchResult = await FetchSyncDataAsync(blockchainService, cancellationToken);

        if (!fetchResult.IsSuccess)
            return new FailureResult<IBitcoinWallet>(fetchResult.Failures);

        return new SuccessResult<IBitcoinWallet>(
            ApplySync(fetchResult.Value, DateTimeOffset.UtcNow)
        );
    }

    /// <summary>
    /// Fetches the complete history and balance without mutating this wallet. Apply the result
    /// to a freshly loaded wallet/portfolio afterwards, which keeps concurrent edits safe.
    /// </summary>
    public async Task<IResult<BitcoinWalletSyncData>> FetchSyncDataAsync(
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(blockchainService);

        var addresses = Descriptor is null
            ? Addresses
            : await blockchainService.DiscoverAddressesAsync(Descriptor, cancellationToken);

        // Discovery extends the address range as the wallet receives funds, so sync the discovered
        // set (and persist it through the returned wallet) instead of the previously stored one.
        var wallet = addresses == Addresses ? this : WithAddresses(addresses);

        var newBalance = await blockchainService.GetCurrentBalanceAsync(addresses, cancellationToken);

        // Always re-import the complete history: the balance is only a cache of the
        // chain, while the flows are the source of truth. This also repairs wallets
        // whose stored history was truncated by the legacy 25-transaction import.
        var history = await blockchainService.GetTransactionsAsync(wallet, cancellationToken);

        var transactions = history
            .Transactions.Where(transaction => transaction.BtcAmount != BitcoinAmount.Zero)
            .ToList();

        // A bounded import intentionally skips the oldest transactions of very busy
        // addresses; the portfolio aggregates that older net from the on-chain
        // statistics. Only a *complete* history must reconcile exactly, so a genuine
        // sync bug still fails loudly instead of being papered over.
        if (history.IsComplete && !MatchesBalance(transactions, newBalance))
        {
            return new FailureResult<BitcoinWalletSyncData>(
                new BitcoinWalletHistoryMismatchFailure(
                    Id,
                    newBalance.Amount,
                    NetBitcoin(transactions)
                )
            );
        }

        return new SuccessResult<BitcoinWalletSyncData>(
            new BitcoinWalletSyncData(
                addresses,
                newBalance,
                transactions,
                history.IsComplete,
                history.OnChainTransactionCount
            )
        );
    }

    /// <summary>
    /// Applies fetched history to this wallet and marks the sync as successful.
    /// </summary>
    public IBitcoinWallet ApplySync(BitcoinWalletSyncData data, DateTimeOffset syncedAt)
    {
        ArgumentNullException.ThrowIfNull(data);

        return new BitcoinWallet(
            Id,
            PortfolioId,
            data.Addresses,
            WalletName,
            Network,
            ConnectedDate,
            data.Balance,
            data.Transactions,
            syncedAt,
            Avatar,
            TreatTransactionsAsInvestments,
            Descriptor,
            brand: Brand
        );
    }

    /// <summary>
    /// Returns a copy recording that a sync is pending or in progress while keeping the previous
    /// result and history intact.
    /// </summary>
    public IBitcoinWallet WithSyncRequested(DateTimeOffset requestedAt) =>
        new BitcoinWallet(
            Id,
            PortfolioId,
            Addresses,
            WalletName,
            Network,
            ConnectedDate,
            Balance,
            Transactions,
            LastSynced,
            Avatar,
            TreatTransactionsAsInvestments,
            Descriptor,
            brand: Brand,
            lastSyncFailedAt: LastSyncFailedAt,
            lastSyncFailureCode: LastSyncFailureCode,
            syncRequestedAt: requestedAt
        );

    /// <summary>
    /// Returns a copy recording a failed sync attempt while keeping the last successful sync
    /// and history intact.
    /// </summary>
    public IBitcoinWallet WithSyncFailure(DateTimeOffset failedAt, string failureCode)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(failureCode);

        return new BitcoinWallet(
            Id,
            PortfolioId,
            Addresses,
            WalletName,
            Network,
            ConnectedDate,
            Balance,
            Transactions,
            LastSynced,
            Avatar,
            TreatTransactionsAsInvestments,
            Descriptor,
            brand: Brand,
            lastSyncFailedAt: failedAt,
            lastSyncFailureCode: failureCode
        );
    }

    private static bool MatchesBalance(
        IReadOnlyCollection<BlockchainTransaction> transactions,
        BitcoinAmount balance
    ) => NetBitcoin(transactions) == balance.Amount;

    private static decimal NetBitcoin(IReadOnlyCollection<BlockchainTransaction> transactions) =>
        transactions.Sum(transaction => transaction.Type switch
        {
            TransactionType.Received => transaction.BtcAmount.Amount,
            TransactionType.Sent => -transaction.BtcAmount.Amount,
            _ => 0m,
        });

    /// <summary>
    /// Returns a copy of this wallet carrying the supplied transactions, keeping every other
    /// property intact.
    /// </summary>
    public IBitcoinWallet WithTransactions(IReadOnlyCollection<BlockchainTransaction> transactions)
    {
        ArgumentNullException.ThrowIfNull(transactions);

        return new BitcoinWallet(
            Id,
            PortfolioId,
            Addresses,
            WalletName,
            Network,
            ConnectedDate,
            Balance,
            transactions,
            LastSynced,
            Avatar,
            TreatTransactionsAsInvestments,
            Descriptor,
            brand: Brand,
            lastSyncFailedAt: LastSyncFailedAt,
            lastSyncFailureCode: LastSyncFailureCode,
            syncRequestedAt: SyncRequestedAt
        );
    }

    /// <summary>
    /// Returns a copy of this wallet carrying a new user-facing name and avatar. Only the
    /// presentation changes: addresses, balance, history and the investment flag stay as they are.
    /// </summary>
    public IBitcoinWallet WithIdentity(WalletName walletName, WalletAvatar avatar)
    {
        ArgumentNullException.ThrowIfNull(walletName);
        ArgumentNullException.ThrowIfNull(avatar);

        return new BitcoinWallet(
            Id,
            PortfolioId,
            Addresses,
            walletName,
            Network,
            ConnectedDate,
            Balance,
            Transactions,
            LastSynced,
            avatar,
            TreatTransactionsAsInvestments,
            Descriptor,
            brand: Brand,
            lastSyncFailedAt: LastSyncFailedAt,
            lastSyncFailureCode: LastSyncFailureCode,
            syncRequestedAt: SyncRequestedAt
        );
    }

    /// <summary>
    /// Returns a copy this wallet carrying a new address range, keeping every other property
    /// intact. Used when a watch-only import discovers addresses beyond the stored range.
    /// </summary>
    private IBitcoinWallet WithAddresses(BitcoinAddresses addresses)
    {
        ArgumentNullException.ThrowIfNull(addresses);

        return new BitcoinWallet(
            Id,
            PortfolioId,
            addresses,
            WalletName,
            Network,
            ConnectedDate,
            Balance,
            Transactions,
            LastSynced,
            Avatar,
            TreatTransactionsAsInvestments,
            Descriptor,
            brand: Brand,
            lastSyncFailedAt: LastSyncFailedAt,
            lastSyncFailureCode: LastSyncFailureCode,
            syncRequestedAt: SyncRequestedAt
        );
    }

    /// <summary>
    /// Returns a copy whose transactions are valued in <paramref name="newDisplayCurrency"/> using the
    /// supplied Bitcoin price per transaction date. Transactions without a known price keep their
    /// current display value.
    /// </summary>
    public IBitcoinWallet ChangeDisplayCurrency(
        FiatCurrency newDisplayCurrency,
        IReadOnlyDictionary<DateOnly, FiatAmount> bitcoinPriceByDate
    )
    {
        ArgumentNullException.ThrowIfNull(newDisplayCurrency);
        ArgumentNullException.ThrowIfNull(bitcoinPriceByDate);

        if (Transactions.Count == 0)
            return this;

        var updatedTransactions = new List<BlockchainTransaction>(Transactions.Count);
        var changed = false;

        foreach (var transaction in Transactions)
        {
            var updatedTransaction = bitcoinPriceByDate.TryGetValue(transaction.Timestamp.ToDate(), out var price)
                ? transaction with
                {
                    FiatAmountInDisplayCurrency = new FiatAmount(
                        transaction.BtcAmount.Amount * price.Amount,
                        newDisplayCurrency
                    )
                }
                : transaction;

            if (!updatedTransaction.Equals(transaction))
                changed = true;

            updatedTransactions.Add(updatedTransaction);
        }

        return changed ? WithTransactions(updatedTransactions) : this;
    }

    public static IBitcoinWallet Create(
        PortfolioId portfolioId,
        BitcoinAddresses addresses,
        WalletName walletName,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        WatchOnlyDescriptor? descriptor = null,
        WalletIcon? brand = null
    )
    {
        ArgumentNullException.ThrowIfNull(addresses);

        // A watch-only import always starts with the descriptor's first address; the rest of the
        // range is discovered during the background import.
        var effectiveAddresses = descriptor is null
            ? addresses
            : BitcoinAddresses.From([descriptor.PrimaryAddress]);

        var effectiveAvatar = avatar ?? new WalletAvatar();

        if (brand is not null && !brand.IsBrand)
            throw new ArgumentException("Brand must be a brand code such as \"brand:ledger\".");

        return new BitcoinWallet(
            id: new BitcoinWalletId(Guid.NewGuid()),
            portfolioId: portfolioId,
            addresses: effectiveAddresses,
            walletName: walletName,
            network: BlockchainNetwork.BitcoinMainnet,
            connectedDate: DateTimeOffset.UtcNow,
            balance: BitcoinAmount.Zero,
            transactions: new List<BlockchainTransaction>(),
            avatar: effectiveAvatar,
            treatTransactionsAsInvestments: treatTransactionsAsInvestments,
            descriptor: descriptor,
            // The client also sends the brand separately, so a wallet connected with a custom
            // avatar still remembers its logo. Older clients only send the brand as the starting
            // avatar; fall back to that.
            brand: brand ?? (effectiveAvatar.Icon.IsBrand ? effectiveAvatar.Icon : null)
        );
    }
}