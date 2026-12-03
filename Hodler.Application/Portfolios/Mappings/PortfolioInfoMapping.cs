using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.Application.Portfolios.Mappings;

public class PortfolioInfoMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        // The aggregate owns the ledger projection so the API never has to decide which
        // transactions count toward the metrics.
        config
            .NewConfig<IPortfolio, PortfolioInfo>()
            .MapWith(src => src.GetPortfolioInfo());

        config
            .NewConfig<Transaction, TransactionInfo>()
            .MapWith(src => new TransactionInfo(
                src.Id,
                src.Type,
                src.FiatAmountInDisplayCurrency,
                src.BtcAmount,
                src.MarketPriceInUsd,
                src.Timestamp,
                src.TransactionSource,
                src.Note
            ));

        config
            .NewConfig<FiatAmount, decimal>()
            .MapWith(src => src.Amount);

    }
}
