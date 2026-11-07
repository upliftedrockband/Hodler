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
                    .Select(x => x.Adapt<BitcoinWallet, IBitcoinWallet>())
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
            .NewConfig<BitcoinWallet, IBitcoinWallet>()
            .MapWith(wallet => new Domain.Portfolios.Models.BitcoinWallets.BitcoinWallet(
                new BitcoinWalletId(wallet.BitcoinWalletId),
                new PortfolioId(wallet.PortfolioId),
                new BitcoinAddress(wallet.Address),
                new WalletName(wallet.WalletName),
                BlockchainNetwork.FromChainId(wallet.Network),
                wallet.ConnectedDate,
                new BitcoinAmount(wallet.Balance),
                wallet.BlockchainTransactions
                    .Select(t => t.Adapt<BlockchainTransaction, Domain.Portfolios.Models.BitcoinWallets.BlockchainTransaction>())
                    .ToList(),
                wallet.LastSynced,
                new WalletAvatar(new WalletIcon(wallet.AvatarIcon), new WalletColor(wallet.AvatarColor)),
                wallet.TreatTransactionsAsInvestments
            ));

        config
            .NewConfig<IBitcoinWallet, BitcoinWallet>()
            .Map(dest => dest.BitcoinWalletId, src => src.Id.Value)
            .Map(dest => dest.PortfolioId, src => src.PortfolioId.Value)
            .Map(dest => dest.Address, src => src.Address.Value)
            .Map(dest => dest.WalletName, src => src.WalletName)
            .Map(dest => dest.Network, src => src.Network.ChainId)
            .Map(dest => dest.ConnectedDate, src => src.ConnectedDate)
            .Map(dest => dest.LastSynced, src => src.LastSynced)
            .Map(dest => dest.BlockchainTransactions, src => src.Transactions)
            .Map(dest => dest.Balance, src => src.Balance.Amount)
            .Map(dest => dest.AvatarIcon, src => src.Avatar.Icon.Value)
            .Map(dest => dest.AvatarColor, src => src.Avatar.Color.Value)
            .Map(dest => dest.TreatTransactionsAsInvestments, src => src.TreatTransactionsAsInvestments);

        config
            .NewConfig<BlockchainTransaction, Domain.Portfolios.Models.BitcoinWallets.BlockchainTransaction>()
            .MapWith(x => new Domain.Portfolios.Models.BitcoinWallets.BlockchainTransaction(
                TransactionHash: new TransactionHash(x.TransactionHash),
                Status: x.Status.ToEnum<BlockchainTransactionStatus>(),
                FromAddress: new BitcoinAddress(x.FromAddress),
                ToAddress: new BitcoinAddress(x.ToAddress),
                FiatFee: new FiatAmount(x.NetworkFeeInUsd, FiatCurrency.UsDollar),
                BitcoinWalletId: new BitcoinWalletId(x.BitcoinWalletId),
                PortfolioId: new PortfolioId(x.PortfolioId),
                TransactionId: new TransactionId(x.TransactionId),
                Type: x.Type.ToEnum<TransactionType>(),
                FiatAmountInUsd: new FiatAmount(x.FiatValueInUsd, FiatCurrency.UsDollar),
                BtcAmount: new BitcoinAmount(x.BtcAmount),
                Timestamp: x.Timestamp,
                MarketPriceInUsd: new FiatAmount(x.MarketPriceInUsd, FiatCurrency.UsDollar),
                TransactionSource: MapTransactionSource(x),
                FiatAmountInDisplayCurrency: new FiatAmount(
                    x.FiatAmountInDisplayCurrency ?? x.FiatValueInUsd,
                    FiatCurrency.GetById(x.Portfolio.DisplayCurrency)
                ),
                TransactionFee: new BitcoinAmount(x.NetworkFeeInBtc),
                Note: x.Note
            ));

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

    private static ITransactionSource MapTransactionSource(BlockchainTransaction transaction) =>
        transaction.SourceType switch
        {
            null => TransactionSource.FromWallet(new BitcoinWalletId(transaction.BitcoinWalletId)),
            var sourceType when sourceType == (int)TransactionSourceType.Wallet =>
                TransactionSource.FromWallet(
                    transaction.SourceIdentifier == null
                        ? new BitcoinWalletId(transaction.BitcoinWalletId)
                        : new BitcoinWalletId(Guid.Parse(transaction.SourceIdentifier)),
                    transaction.SourceName
                ),
            _ => TransactionSource.FromExchange(
                transaction.SourceIdentifier == null
                    ? null
                    : (CryptoExchangeName)int.Parse(transaction.SourceIdentifier),
                transaction.SourceName
            )
        };
}