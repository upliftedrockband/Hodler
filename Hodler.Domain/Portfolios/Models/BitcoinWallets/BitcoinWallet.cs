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
        WatchOnlyDescriptor? descriptor = null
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
    }

    public BitcoinWalletId Id { get; }
    public PortfolioId PortfolioId { get; }
    public BitcoinAddresses Addresses { get; }
    public WalletName WalletName { get; }
    public BlockchainNetwork Network { get; }
    public DateTimeOffset ConnectedDate { get; }
    public DateTimeOffset? LastSynced { get; }
    public BitcoinAmount Balance { get; }
    public IReadOnlyCollection<BlockchainTransaction> Transactions { get; }
    public WalletAvatar Avatar { get; }
    public bool TreatTransactionsAsInvestments { get; }

    /// <summary>
    /// The watch-only descriptor or extended public key the wallet was imported from, when it
    /// was not connected by entering individual addresses.
    /// </summary>
    public WatchOnlyDescriptor? Descriptor { get; }

    public async Task<IResult<IBitcoinWallet>> SyncAsync(
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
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
            return new FailureResult<IBitcoinWallet>(
                new BitcoinWalletHistoryMismatchFailure(
                    Id,
                    newBalance.Amount,
                    NetBitcoin(transactions)
                )
            );
        }

        return new SuccessResult<IBitcoinWallet>(
            new BitcoinWallet(
                Id,
                PortfolioId,
                addresses,
                WalletName,
                Network,
                ConnectedDate,
                newBalance,
                transactions,
                DateTimeOffset.UtcNow,
                Avatar,
                TreatTransactionsAsInvestments,
                Descriptor
            )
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
            Descriptor
        );
    }

    /// <summary>
    /// Returns a copy of this wallet carrying a new address range, keeping every other property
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
            Descriptor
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
        WatchOnlyDescriptor? descriptor = null
    )
    {
        ArgumentNullException.ThrowIfNull(addresses);

        // A watch-only import always starts with the descriptor's first address; the rest of the
        // range is discovered during the background import.
        var effectiveAddresses = descriptor is null
            ? addresses
            : BitcoinAddresses.From([descriptor.PrimaryAddress]);

        return new BitcoinWallet(
            id: new BitcoinWalletId(Guid.NewGuid()),
            portfolioId: portfolioId,
            addresses: effectiveAddresses,
            walletName: walletName,
            network: BlockchainNetwork.BitcoinMainnet,
            connectedDate: DateTimeOffset.UtcNow,
            balance: BitcoinAmount.Zero,
            transactions: new List<BlockchainTransaction>(),
            avatar: avatar ?? new WalletAvatar(),
            treatTransactionsAsInvestments: treatTransactionsAsInvestments,
            descriptor: descriptor
        );
    }
}