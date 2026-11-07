using System.Collections.ObjectModel;
using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using ZLinq;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public class BitcoinWallets : ReadOnlyCollection<IBitcoinWallet>, IBitcoinWallets
{
    public BitcoinWallets(IEnumerable<IBitcoinWallet> list) : base(EnsureIsValid(list))
    {
    }

    public bool AlreadyConnected(BitcoinAddress address) =>
        this
            .AsValueEnumerable()
            .Any(w => w.Address.Value == address.Value);

    public bool AlreadyConnected(BitcoinWalletId walletId) =>
        this.AsValueEnumerable()
            .Any(w => w.Id.Value == walletId.Value);

    public async Task<IBitcoinWallets> ConnectWalletAsync(
        PortfolioId id,
        BitcoinAddress address,
        WalletName walletName,
        IBitcoinBlockchainService blockchainService,
        WalletAvatar? avatar = null,
        bool treatTransactionsAsInvestments = false,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(id);
        ArgumentNullException.ThrowIfNull(address);
        ArgumentNullException.ThrowIfNull(walletName);

        var newWallet = BitcoinWallet.Create(
            id,
            address,
            walletName,
            avatar,
            treatTransactionsAsInvestments
        );

        // TODO: Do syncing async with events after implementing transactional outbox
        newWallet = await newWallet.SyncAsync(blockchainService, cancellationToken);

        return new BitcoinWallets(this.Append(newWallet).ToList());
    }

    public IBitcoinWallets Disconnect(BitcoinWalletId walletId) =>
        new BitcoinWallets(
            this
                .AsValueEnumerable()
                .Where(x => x.Id != walletId)
                .ToList()
        );

    public async Task<SyncResult<IBitcoinWallets>> SyncWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(blockchainService);

        var wallet = FindById(walletId);

        if (wallet == null)
            return new SyncResult<IBitcoinWallets>(false, this);

        try
        {
            var updatedWallet = await wallet.SyncAsync(blockchainService, cancellationToken);

            var syncedWallet = new BitcoinWallets(this
                .AsValueEnumerable()
                .Where(x => x.Id.Value != walletId.Value)
                .Append(updatedWallet)
                .ToList()
            );

            return new SyncResult<IBitcoinWallets>(true, syncedWallet);
        }
        catch (Exception)
        {
            return new SyncResult<IBitcoinWallets>(false, this);
        }

    }

    /// <summary>
    /// Re-values every blockchain transaction in <paramref name="newDisplayCurrency"/> by fetching the
    /// Bitcoin price for the whole wallet transaction period in one call.
    /// </summary>
    public async Task<IBitcoinWallets> ChangeDisplayCurrencyAsync(
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        FiatCurrency newDisplayCurrency,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(historicalBitcoinPriceProvider);
        ArgumentNullException.ThrowIfNull(newDisplayCurrency);

        var transactions = this
            .AsValueEnumerable()
            .SelectMany(wallet => wallet.Transactions)
            .ToList();

        if (transactions.Count == 0)
            return this;

        var transactionDates = transactions
            .AsValueEnumerable()
            .Select(transaction => transaction.Timestamp.ToDate())
            .ToList();

        var historicalPrices = await historicalBitcoinPriceProvider.GetHistoricalPriceOfDateIntervalAsync(
            newDisplayCurrency,
            transactionDates.Min(),
            transactionDates.Max(),
            cancellationToken
        );

        var bitcoinPriceByDate = historicalPrices
            .ToDictionary(entry => entry.Key, entry => entry.Value.Price);

        var updatedWallets = new List<IBitcoinWallet>(Count);
        var changed = false;

        foreach (var wallet in this)
        {
            var updatedWallet = wallet.ChangeDisplayCurrency(newDisplayCurrency, bitcoinPriceByDate);

            if (!ReferenceEquals(updatedWallet, wallet))
                changed = true;

            updatedWallets.Add(updatedWallet);
        }

        return changed ? new BitcoinWallets(updatedWallets) : this;
    }

    public IBitcoinWallet? FindById(BitcoinWalletId walletId) =>
        this
            .AsValueEnumerable()
            .FirstOrDefault(w => w.Id == walletId);

    private static IList<IBitcoinWallet> EnsureIsValid(IEnumerable<IBitcoinWallet> list)
    {
        return list
            .AsValueEnumerable()
            .OrderByDescending(x => x.ConnectedDate)
            .ToList();
    }
}