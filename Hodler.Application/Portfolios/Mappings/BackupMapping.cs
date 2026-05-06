using System.Net.Mime;
using Hodler.Application.Portfolios.Backup;
using Hodler.Domain.Portfolios.Models.Transactions;
using Mapster;

namespace Hodler.Application.Portfolios.Mappings;

public class BackupMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<Transaction, BackupTransactionDto>()
            .Map(dest => dest.Id, src => src.Id.Value)
            .Map(dest => dest.FiatAmountInUsd, src => src.FiatAmountInUsd.Amount)
            .Map(dest => dest.BtcAmount, src => src.BtcAmount.Amount)
            .Map(dest => dest.MarketPriceInUsd, src => src.MarketPriceInUsd.Amount)
            .Map(dest => dest.Source, src =>
                src.TransactionSource.Type != TransactionSourceType.Unknown
                    ? src.TransactionSource.Adapt<BackupTransactionSourceDto>()
                    : null);

        config
            .NewConfig<ITransactionSource, BackupTransactionSourceDto>()
            .Map(dest => dest.Type, src => src.Type)
            .Map(dest => dest.Identifier, src => src.Identifier)
            .Map(dest => dest.Name, src => src.Name);
    }
}
