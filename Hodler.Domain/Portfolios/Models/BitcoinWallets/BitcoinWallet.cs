using Corz.Extensions.DateTime;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public class BitcoinWallet : IBitcoinWallet
{
    public BitcoinWallet(
        BitcoinWalletId id,
        PortfolioId portfolioId,
        BitcoinAddress address,
        WalletName walletName,
        BlockchainNetwork network,
        DateTimeOffset connectedDate,
        BitcoinAmount balance,
        IReadOnlyCollection<BlockchainTransaction> transactions,
        DateTimeOffset? lastSynced = null,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false
    )
    {
        ArgumentNullException.ThrowIfNull(id);
        ArgumentNullException.ThrowIfNull(portfolioId);
        ArgumentNullException.ThrowIfNull(address);
        ArgumentNullException.ThrowIfNull(walletName);
        ArgumentNullException.ThrowIfNull(network);
        ArgumentNullException.ThrowIfNull(balance);

        Id = id;
        PortfolioId = portfolioId;
        Address = address;
        WalletName = walletName;
        Network = network;
        ConnectedDate = connectedDate;
        Balance = balance;
        Transactions = transactions;
        LastSynced = lastSynced;
        Avatar = avatar ?? new WalletAvatar();
        TreatTransactionsAsInvestments = treatTransactionsAsInvestments;
    }

    public BitcoinWalletId Id { get; }
    public PortfolioId PortfolioId { get; }
    public BitcoinAddress Address { get; }
    public WalletName WalletName { get; }
    public BlockchainNetwork Network { get; }
    public DateTimeOffset ConnectedDate { get; }
    public DateTimeOffset? LastSynced { get; }
    public BitcoinAmount Balance { get; }
    public IReadOnlyCollection<BlockchainTransaction> Transactions { get; }
    public WalletAvatar Avatar { get; }
    public bool TreatTransactionsAsInvestments { get; }

    public async Task<IBitcoinWallet> SyncAsync(
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
        var transactions = Transactions;
        var newBalance = await blockchainService.GetCurrentBalanceAsync(Address, cancellationToken);

        if (newBalance != BitcoinAmount.Zero && Balance != newBalance)
        {
            transactions = (await blockchainService.GetTransactionsAsync(this, cancellationToken))
                .Where(t => t.BtcAmount != BitcoinAmount.Zero)
                .ToList();
        }

        return new BitcoinWallet(
            Id,
            PortfolioId,
            Address,
            WalletName,
            Network,
            ConnectedDate,
            newBalance,
            transactions,
            DateTimeOffset.UtcNow,
            Avatar,
            TreatTransactionsAsInvestments
        );
    }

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
            Address,
            WalletName,
            Network,
            ConnectedDate,
            Balance,
            transactions,
            LastSynced,
            Avatar,
            TreatTransactionsAsInvestments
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
        BitcoinAddress address,
        WalletName walletName,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false
    )
    {
        return new BitcoinWallet(
            id: new BitcoinWalletId(Guid.NewGuid()),
            portfolioId: portfolioId,
            address: address,
            walletName: walletName,
            network: BlockchainNetwork.BitcoinMainnet,
            connectedDate: DateTimeOffset.UtcNow,
            balance: BitcoinAmount.Zero,
            transactions: new List<BlockchainTransaction>(),
            avatar: avatar ?? new WalletAvatar(),
            treatTransactionsAsInvestments: treatTransactionsAsInvestments
        );
    }
}