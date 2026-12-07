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
            .MapWith(src => ToTransactionSource(src));
    }

    /// <summary>
    /// Parses a client-supplied source defensively. Malformed or undefined
    /// identifiers become <see cref="TransactionSource.Unknown"/> instead of
    /// throwing during mapping; the controller rejects them before this point.
    /// </summary>
    private static ITransactionSource ToTransactionSource(TransactionSourceDto src)
    {
        if (src.Type == TransactionSourceType.Wallet)
        {
            if (string.IsNullOrWhiteSpace(src.Identifier))
                return TransactionSource.FromWallet(null, src.Name);

            return Guid.TryParse(src.Identifier, out var walletId) && walletId != Guid.Empty
                ? TransactionSource.FromWallet(new BitcoinWalletId(walletId), src.Name)
                : TransactionSource.Unknown;
        }

        if (src.Type == TransactionSourceType.CryptoExchange)
        {
            if (string.IsNullOrWhiteSpace(src.Identifier))
                return TransactionSource.FromExchange(null, src.Name);

            return int.TryParse(src.Identifier, out var exchangeId)
                   && Enum.IsDefined(typeof(CryptoExchangeName), exchangeId)
                ? TransactionSource.FromExchange((CryptoExchangeName)exchangeId, src.Name)
                : TransactionSource.Unknown;
        }

        return TransactionSource.Unknown;
    }

    /// <summary>
    /// A single response is bounded so an oversized ledger cannot exhaust server memory or
    /// the client while serializing. Clients see <c>TotalTransactions</c>/<c>Truncated</c>.
    /// </summary>
    internal const int MaxTransactionsInResponse = 50_000;

    internal static PortfolioTransactionsDto MapPortfolioTransactions(PortfolioInfo src)
    {
        var total = src.Transactions.Count;
        var page = total > MaxTransactionsInResponse
            ? src.Transactions.Take(MaxTransactionsInResponse)
            : src.Transactions;

        var txs = page.Select(x => x.Adapt<TransactionInfoDto>()).ToList();
        return new PortfolioTransactionsDto(
            src.Id.Value,
            txs,
            src.NetBtc,
            src.NetFiatAmount?.Adapt<FiatAmountDto>(),
            total,
            total > MaxTransactionsInResponse
        );
    }
}