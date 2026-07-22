using Hodler.Contracts.Portfolios.AddTransaction;
using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Contracts.Shared;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Mapster;
using CryptoExchangeName = Hodler.Domain.CryptoExchanges.Models.CryptoExchangeName;

namespace Hodler.ApiService.Mappings.Portfolios;

public class PortfolioInfoMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<PortfolioInfo, PortfolioTransactionsDto>()
            .MapWith(src => MapPortfolioTransactions(src));

        config
            .NewConfig<TransactionInfo, TransactionInfoDto>()
            .MapWith((src) =>
                new TransactionInfoDto(
                    src.Id.Value,
                    src.Type,
                    src.FiatAmount.Adapt<FiatAmountDto>(),
                    src.BtcAmount.Amount,
                    src.MarketPrice.Adapt<FiatAmountDto>(),
                    src.Timestamp,
                    src.TransactionSource.Adapt<TransactionSourceDto>(),
                    src.Notes,
                    src.TotalFiatAmount.Adapt<FiatAmountDto>()
                ));

        config
            .NewConfig<ITransactionSource, TransactionSourceDto>()
            .Map(dest => dest.Type, src => src.Type)
            .Map(dest => dest.Identifier, src => src.Identifier)
            .Map(dest => dest.Name, src => src.Name);

        config
            .NewConfig<TransactionSourceDto, ITransactionSource>()
            .MapWith(src =>
                src.Type == TransactionSourceType.Unknown
                    ? TransactionSource.Unknown
                    : src.Type == TransactionSourceType.Wallet
                        ? TransactionSource.FromWallet(string.IsNullOrWhiteSpace(src.Identifier)
                            ? null
                            : new BitcoinWalletId(Guid.Parse(src.Identifier)), src.Name)
                        : TransactionSource.FromExchange(string.IsNullOrWhiteSpace(src.Identifier)
                            ? null
                            : (CryptoExchangeName)int.Parse(src.Identifier), src.Name)
            );
    }

    private static PortfolioTransactionsDto MapPortfolioTransactions(PortfolioInfo src)
    {
        var txs = src.Transactions.Select(x => x.Adapt<TransactionInfoDto>()).ToList();
        var netBtc = src.Transactions.Sum(x =>
            x.Type == TransactionType.Sell || x.Type == TransactionType.Sent
                ? -x.BtcAmount.Amount
                : x.Type == TransactionType.Buy || x.Type == TransactionType.Received
                    ? x.BtcAmount.Amount
                    : 0m);
        var netFiat = src.Transactions
            .Where(x => x.FiatAmount.Amount > 0)
            .Sum(x => x.Type == TransactionType.Sell || x.Type == TransactionType.Sent
                ? -x.FiatAmount.Amount
                : x.FiatAmount.Amount);
        var firstTx = src.Transactions.FirstOrDefault();
        var currency = firstTx != null ? firstTx.FiatAmount.FiatCurrency : null;
        var contractCurrency = currency != null
            ? (Hodler.Contracts.Shared.FiatCurrency)currency.Id
            : Hodler.Contracts.Shared.FiatCurrency.UsDollar;
        return new PortfolioTransactionsDto(
            src.Id.Value,
            txs,
            netBtc,
            currency != null && netFiat != 0
                ? new FiatAmountDto { Amount = Math.Abs(netFiat), FiatCurrency = contractCurrency }
                : null
        );
    }
}