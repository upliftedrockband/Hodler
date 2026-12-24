using System.Collections.ObjectModel;
using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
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
            .Any(w => w.Addresses.ContainsAddress(address));

    public bool AlreadyConnected(BitcoinWalletId walletId) =>
        this.AsValueEnumerable()
            .Any(w => w.Id.Value == walletId.Value);

    public IBitcoinWallets Disconnect(BitcoinWalletId walletId) =>
        new BitcoinWallets(
            this
                .AsValueEnumerable()
                .Where(x => x.Id != walletId)
                .ToList()
        );

    public async Task<IResult<IBitcoinWallets>> SyncWalletAsync(
        BitcoinWalletId walletId,
        IBitcoinBlockchainService blockchainService,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(blockchainService);

        var wallet = FindById(walletId);

        if (wallet == null)
            return new FailureResult<IBitcoinWallets>(
                new BitcoinWalletIsNotConnectedFailure(walletId)
            );

        var syncResult = await wallet.SyncAsync(blockchainService, cancellationToken);

        if (!syncResult.IsSuccess)
            return new FailureResult<IBitcoinWallets>(syncResult.Failures);

        var syncedWallet = new BitcoinWallets(
            this
                .AsValueEnumerable()
                .Where(x => x.Id.Value != walletId.Value)
                .Append(syncResult.Value)
                .ToList()
        );

        return new SuccessResult<IBitcoinWallets>(syncedWallet);
    }

    public IBitcoinWallets ApplySync(
        BitcoinWalletId walletId,
        BitcoinWalletSyncData data,
        DateTimeOffset syncedAt
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);
        ArgumentNullException.ThrowIfNull(data);

        return new BitcoinWallets(
            this
                .AsValueEnumerable()
                .Select(wallet =>
                    wallet.Id == walletId ? wallet.ApplySync(data, syncedAt) : wallet
                )
                .ToList()
        );
    }

    public IBitcoinWallets WithSyncRequested(
        BitcoinWalletId walletId,
        DateTimeOffset requestedAt
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);

        return new BitcoinWallets(
            this
                .AsValueEnumerable()
                .Select(wallet =>
                    wallet.Id == walletId ? wallet.WithSyncRequested(requestedAt) : wallet
                )
                .ToList()
        );
    }

    public IBitcoinWallets WithSyncFailure(
        BitcoinWalletId walletId,
        DateTimeOffset failedAt,
        string failureCode
    )
    {
        ArgumentNullException.ThrowIfNull(walletId);

        return new BitcoinWallets(
            this
                .AsValueEnumerable()
                .Select(wallet =>
                    wallet.Id == walletId ? wallet.WithSyncFailure(failedAt, failureCode) : wallet
                )
                .ToList()
        );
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