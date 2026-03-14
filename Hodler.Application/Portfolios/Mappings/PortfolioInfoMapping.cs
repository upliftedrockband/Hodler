using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.Application.Portfolios.Mappings;

public class PortfolioInfoMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<IPortfolio, PortfolioInfo>()
            .MapWith(src => new PortfolioInfo(
                src.Id,
                src.ManualTransactions
                    .Where(x => !x.IsRemoved)
                    .Select(x => x.Adapt<TransactionInfo>()).ToList()
            ));

        config
            .NewConfig<Transaction, TransactionInfo>()
            .MapWith(src => new TransactionInfo(
                src.Id,
                src.Type,
                src.FiatAmountInUsd,
                src.BtcAmount,
                src.MarketPriceInUsd,
                src.Timestamp,
                src.TransactionSource
            ));

        config
            .NewConfig<FiatAmount, decimal>()
            .MapWith(src => src.Amount);

    }
}