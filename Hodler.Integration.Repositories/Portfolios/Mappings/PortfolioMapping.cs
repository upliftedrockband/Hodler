using Corz.Extensions.Enumeration;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Integration.Repositories.Portfolios.Entities;
using Mapster;
using BitcoinWallet = Hodler.Integration.Repositories.Portfolios.Entities.BitcoinWallet;
using Portfolio = Hodler.Integration.Repositories.Portfolios.Entities.Portfolio;
using BlockchainTransaction = Hodler.Integration.Repositories.Portfolios.Entities.BlockchainTransaction;
using ConnectedExchange = Hodler.Integration.Repositories.Portfolios.Entities.ConnectedExchange;

namespace Hodler.Integration.Repositories.Portfolios.Mappings;

public class PortfolioMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<Portfolio, IPortfolio>()
            .MapWith(portfolio => new Domain.Portfolios.Models.Portfolio(
                new PortfolioId(portfolio.PortfolioId),
                new ManualTransactions(portfolio.ManualTransactions.Select(x =>
                    x.Adapt<ManualTransaction, Transaction>())
                ),
                new UserId(Guid.Parse(portfolio.UserId)),
                FiatCurrency.GetById(portfolio.DisplayCurrency),
                new BitcoinWallets(portfolio.BitcoinWallets
                    .Select(wallet => MapBitcoinWallet(wallet, FiatCurrency.GetById(portfolio.DisplayCurrency)))
                    .ToList()
                ),
                new ConnectedExchanges(portfolio.ConnectedExchanges
                    .Select(x => x.Adapt<ConnectedExchange, IConnectedExchange>())
                    .ToList()
                ),
                portfolio.TaxExemptionMinimumHoldingPeriod
            ));

        config
            .NewConfig<IPortfolio, Portfolio>()
            .MapWith(x => new Portfolio
            {
                PortfolioId = x.Id.Value,
                UserId = x.UserId.Value.ToString(),
                DisplayCurrency = x.DisplayCurrency.Id,
                TaxExemptionMinimumHoldingPeriod = x.TaxExemptionMinimumHoldingPeriod,
                ManualTransactions = x.ManualTransactions
                    .Select(t => t.Adapt<Transaction, ManualTransaction>())
                    .ToList(),
                BitcoinWallets = x.BitcoinWallets
                    .Select(t => t.Adapt<IBitcoinWallet, BitcoinWallet>())
                    .ToList(),
                ConnectedExchanges = x.ConnectedExchanges
                    .Select(e => e.Adapt<IConnectedExchange, ConnectedExchange>())
                    .ToList()
            });

        config
            .NewConfig<ManualTransaction, Transaction>()
            .MapWith(transaction => new Transaction(
                new PortfolioId(transaction.PortfolioId),
                new TransactionId(transaction.TransactionId),
                (TransactionType)transaction.Type,
                new FiatAmount(transaction.FiatAmountInUsd, FiatCurrency.UsDollar),
                new BitcoinAmount(transaction.BtcAmount),
                transaction.Timestamp.ToUniversalTime(),
                new FiatAmount(transaction.MarketPriceInUsd, FiatCurrency.UsDollar),
                transaction.SourceType == null
                    ? TransactionSource.Unknown
                    : transaction.SourceType == (int)TransactionSourceType.Wallet
                        ? TransactionSource.FromWallet(
                            transaction.SourceIdentifier == null ? null : new BitcoinWalletId(Guid.Parse(transaction.SourceIdentifier)),
                            transaction.SourceName
                        )
                        : TransactionSource.FromExchange(
                            transaction.SourceIdentifier == null ? null : (CryptoExchangeName)int.Parse(transaction.SourceIdentifier),
                            transaction.SourceName
                        ),
                transaction.FiatAmountInDisplayCurrency != null
                    ? new FiatAmount(transaction.FiatAmountInDisplayCurrency.Value, FiatCurrency.GetById(transaction.Portfolio.DisplayCurrency))
                    : new FiatAmount(transaction.FiatAmountInUsd, FiatCurrency.UsDollar),
                transaction.Fee == null ? null : new BitcoinAmount(transaction.Fee.Value),
                transaction.Note,
                transaction.IsRemoved)
            );

        config
            .NewConfig<Transaction, ManualTransaction>()
            .MapWith(x => new ManualTransaction
            {
                PortfolioId = x.PortfolioId.Value,
                TransactionId = x.Id.Value,
                Type = (int)x.Type,
                FiatAmountInUsd = x.FiatAmountInUsd.Amount,
                BtcAmount = x.BtcAmount.Amount,
                MarketPriceInUsd = x.MarketPriceInUsd.Amount,
                Timestamp = x.Timestamp.UtcDateTime,
                Fee = x.TransactionFee == null ? null : x.TransactionFee.Amount,
                SourceType = x.TransactionSource.Type == TransactionSourceType.Unknown ? null : (int?)x.TransactionSource.Type,
                SourceIdentifier = x.TransactionSource.Identifier,
                SourceName = x.TransactionSource.Name,
                Note = x.Note,
                IsRemoved = x.IsRemoved,
                FiatAmountInDisplayCurrency = x.FiatAmountInDisplayCurrency.Amount
            });

        config
            .NewConfig<IBitcoinWallet, BitcoinWallet>()
            .Map(dest => dest.BitcoinWalletId, src => src.Id.Value)
            .Map(dest => dest.PortfolioId, src => src.PortfolioId.Value)
            .Map(dest => dest.Addresses, src => src.Addresses.Select(address => address.Value).ToList())
            .Map(dest => dest.Descriptor, src => src.Descriptor == null ? null : src.Descriptor.Value)
            .Map(dest => dest.WalletName, src => src.WalletName)
            .Map(dest => dest.Network, src => src.Network.ChainId)
            .Map(dest => dest.ConnectedDate, src => src.ConnectedDate)
            .Map(dest => dest.LastSynced, src => src.LastSynced)
            .Map(dest => dest.BlockchainTransactions, src => src.Transactions)
            .Map(dest => dest.Balance, src => src.Balance.Amount)
            .Map(dest => dest.AvatarIcon, src => src.Avatar.Icon.Value)
            .Map(dest => dest.AvatarColor, src => src.Avatar.Color.Value)
            .Map(dest => dest.Brand, src => src.Brand == null ? null : src.Brand.Value)
            .Map(dest => dest.TreatTransactionsAsInvestments, src => src.TreatTransactionsAsInvestments)
            .Map(dest => dest.LastSyncFailedAt, src => src.LastSyncFailedAt)
            .Map(dest => dest.LastSyncFailureCode, src => src.LastSyncFailureCode)
            .Map(dest => dest.SyncRequestedAt, src => src.SyncRequestedAt);

        config
            .NewConfig<Domain.Portfolios.Models.BitcoinWallets.BlockchainTransaction, BlockchainTransaction>()
            .Map(dest => dest.PortfolioId, src => src.PortfolioId.Value)
            .Map(dest => dest.BitcoinWalletId, src => src.BitcoinWalletId.Value)
            .Map(dest => dest.BtcAmount, src => src.BtcAmount.Amount)
            .Map(dest => dest.TransactionHash, src => src.TransactionHash.Value)
            .Map(dest => dest.MarketPriceInUsd, src => src.MarketPriceInUsd.Amount)
            .Map(dest => dest.FiatValueInUsd, src => src.FiatAmountInUsd.Amount)
            .Map(dest => dest.Timestamp, src => src.Timestamp)
            .Map(dest => dest.Status, src => (int)src.Status)
            .Map(dest => dest.FromAddress, src => src.FromAddress.Value)
            .Map(dest => dest.ToAddress, src => src.ToAddress.Value)
            .Map(dest => dest.NetworkFeeInBtc, src => src.TransactionFee!.Amount)
            .Map(dest => dest.NetworkFeeInUsd, src => src.FiatFee.Amount)
            .Map(dest => dest.Note, src => src.Note)
            .Map(dest => dest.Type, src => (int)src.Type)
            .Map(dest => dest.TransactionId, src => src.TransactionId.Value)
            .Map(dest => dest.SourceType,
                src => src.TransactionSource.Type == TransactionSourceType.Unknown
                    ? null
                    : (int?)src.TransactionSource.Type)
            .Map(dest => dest.SourceIdentifier, src => src.TransactionSource.Identifier)
            .Map(dest => dest.SourceName, src => src.TransactionSource.Name)
            .Map(dest => dest.FiatAmountInDisplayCurrency,
                src => (decimal?)src.FiatAmountInDisplayCurrency.Amount);

        config
            .NewConfig<ConnectedExchange, IConnectedExchange>()
            .MapWith(exchange => new Domain.Portfolios.Models.ConnectedExchanges.ConnectedExchange(
                new ConnectedExchangeId(exchange.ConnectedExchangeId),
                new PortfolioId(exchange.PortfolioId),
                (CryptoExchangeName)exchange.ExchangeNameId,
                exchange.ConnectedSince,
                exchange.LastSynced
            ));

        config
            .NewConfig<IConnectedExchange, ConnectedExchange>()
            .MapWith(x => new ConnectedExchange
            {
                ConnectedExchangeId = x.Id.Value,
                PortfolioId = x.PortfolioId.Value,
                ExchangeNameId = (int)x.ExchangeName,
                ConnectedSince = x.ConnectedSince,
                LastSynced = x.LastSynced
            });
    }

    private static IBitcoinWallet MapBitcoinWallet(BitcoinWallet wallet, FiatCurrency displayCurrency)
    {
        if (wallet.Addresses is not { Count: > 0 })
        {
            throw new InvalidOperationException(
                $"Bitcoin wallet {wallet.BitcoinWalletId} has no addresses. "
                + "The AddBitcoinWalletAddresses migration must backfill the Addresses column."
            );
        }

        var addresses = new BitcoinAddresses(
            wallet.Addresses.Select(address => new BitcoinAddress(address))
        );

        return new Domain.Portfolios.Models.BitcoinWallets.BitcoinWallet(
            new BitcoinWalletId(wallet.BitcoinWalletId),
            new PortfolioId(wallet.PortfolioId),
            addresses,
            new WalletName(wallet.WalletName),
            BlockchainNetwork.FromChainId(wallet.Network),
            wallet.ConnectedDate,
            new BitcoinAmount(wallet.Balance),
            wallet.BlockchainTransactions
                .Select(transaction => MapBlockchainTransaction(wallet, transaction, displayCurrency))
                .ToList(),
            wallet.LastSynced,
            new WalletAvatar(new WalletIcon(wallet.AvatarIcon), new WalletColor(wallet.AvatarColor)),
            wallet.TreatTransactionsAsInvestments,
            string.IsNullOrWhiteSpace(wallet.Descriptor)
                ? null
                : WatchOnlyDescriptor.Parse(wallet.Descriptor),
            string.IsNullOrWhiteSpace(wallet.Brand) ? null : new WalletIcon(wallet.Brand),
            lastSyncFailedAt: wallet.LastSyncFailedAt,
            lastSyncFailureCode: wallet.LastSyncFailureCode,
            syncRequestedAt: wallet.SyncRequestedAt
        );
    }

    private static Domain.Portfolios.Models.BitcoinWallets.BlockchainTransaction MapBlockchainTransaction(
        BitcoinWallet wallet,
        BlockchainTransaction transaction,
        FiatCurrency displayCurrency
    ) =>
        new(
            TransactionHash: new TransactionHash(transaction.TransactionHash),
            Status: transaction.Status.ToEnum<BlockchainTransactionStatus>(),
            FromAddress: new BitcoinAddress(transaction.FromAddress),
            ToAddress: new BitcoinAddress(transaction.ToAddress),
            FiatFee: new FiatAmount(transaction.NetworkFeeInUsd, FiatCurrency.UsDollar),
            BitcoinWalletId: new BitcoinWalletId(transaction.BitcoinWalletId),
            PortfolioId: new PortfolioId(transaction.PortfolioId),
            TransactionId: MapTransactionId(transaction),
            Type: transaction.Type.ToEnum<TransactionType>(),
            FiatAmountInUsd: new FiatAmount(transaction.FiatValueInUsd, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(transaction.BtcAmount),
            Timestamp: transaction.Timestamp,
            MarketPriceInUsd: new FiatAmount(transaction.MarketPriceInUsd, FiatCurrency.UsDollar),
            TransactionSource: MapTransactionSource(wallet, transaction),
            // Rows written before the display amount column existed have no value; the USD figure is
            // the only one available and is re-valued on the next sync or currency change.
            FiatAmountInDisplayCurrency: new FiatAmount(
                transaction.FiatAmountInDisplayCurrency ?? transaction.FiatValueInUsd,
                displayCurrency
            ),
            TransactionFee: new BitcoinAmount(transaction.NetworkFeeInBtc),
            Note: transaction.Note
        );

    /// <summary>
    /// Rows written before the identifier column existed can hold <see cref="Guid.Empty"/>; fall back
    /// to a deterministic id derived from the on-chain hash so repeated reads stay stable.
    /// </summary>
    private static TransactionId MapTransactionId(BlockchainTransaction transaction) =>
        new(transaction.TransactionId == Guid.Empty
            ? CreateDeterministicId(transaction.TransactionHash)
            : transaction.TransactionId);

    private static Guid CreateDeterministicId(string value)
    {
        var hash = System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(value));
        return new Guid(hash.AsSpan(0, 16));
    }

    private static ITransactionSource MapTransactionSource(BitcoinWallet wallet, BlockchainTransaction transaction) =>
        transaction.SourceType switch
        {
            null => TransactionSource.FromWallet(new BitcoinWalletId(transaction.BitcoinWalletId), wallet.WalletName),
            var sourceType when sourceType == (int)TransactionSourceType.Wallet =>
                TransactionSource.FromWallet(
                    Guid.TryParse(transaction.SourceIdentifier, out var walletId)
                        ? new BitcoinWalletId(walletId)
                        : new BitcoinWalletId(transaction.BitcoinWalletId),
                    transaction.SourceName ?? wallet.WalletName
                ),
            _ => TransactionSource.FromExchange(
                int.TryParse(transaction.SourceIdentifier, out var exchangeId)
                    ? (CryptoExchangeName)exchangeId
                    : null,
                transaction.SourceName
            )
        };
}