using System.Collections.ObjectModel;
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
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(id);
        ArgumentNullException.ThrowIfNull(address);
        ArgumentNullException.ThrowIfNull(walletName);

        var newWallet = BitcoinWallet.Create(id, address, walletName, avatar);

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