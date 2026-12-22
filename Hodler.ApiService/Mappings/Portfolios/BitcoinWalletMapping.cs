using Hodler.Contracts.Portfolios.Wallets;
using Hodler.Contracts.Shared;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Mapster;

namespace Hodler.ApiService.Mappings.Portfolios;

public class BitcoinWalletMapping : IRegister
{
    /// <summary>
    /// Busy addresses can hold tens of thousands of transactions. Returning all of them would
    /// produce multi-megabyte responses, so the payload is capped and the total is reported.
    /// </summary>
    public const int MaxTransactionsInResponse = 250;

    public void Register(TypeAdapterConfig config)
    {
        config
            .NewConfig<IBitcoinWallet, BitcoinWalletDto>()
            .Map(dest => dest.Id, src => src.Id.Value)
            .Map(dest => dest.WalletName, src => src.WalletName)
            .Map(dest => dest.Addresses, src => src.Addresses.Select(address => address.Value).ToList())
            .Map(dest => dest.Balance, src => src.Balance.Amount)
            .Map(dest => dest.ConnectedDate, src => src.ConnectedDate)
            .Map(dest => dest.LastSynced, src => src.LastSynced)
            .Map(dest => dest.SyncStatus, src => src.SyncStatus)
            .Map(dest => dest.SyncFailureCode, src => src.LastSyncFailureCode)
            .Map(dest => dest.Transactions,
                src => src.Transactions
                    .OrderByDescending(transaction => transaction.Timestamp)
                    .Take(MaxTransactionsInResponse))
            .Map(dest => dest.TotalTransactionCount, src => src.Transactions.Count)
            .Map(dest => dest.Icon, src => src.Avatar.Icon.Value)
            .Map(dest => dest.Color, src => src.Avatar.Color.Value)
            .Map(dest => dest.Brand, src => src.Brand == null ? null : src.Brand.Value)
            .Map(dest => dest.TreatTransactionsAsInvestments,
                src => src.TreatTransactionsAsInvestments);

        config
            .NewConfig<IReadOnlyCollection<IBitcoinWallet>, ConnectedWalletsDto>()
            .Map(dest => dest.Wallets,
                src => src
                    .Select(x => x.Adapt<BitcoinWalletDto>())
                    .ToList()
            );

        config
            .NewConfig<BlockchainTransaction, BlockchainTransactionDto>()
            .MapWith(x => new BlockchainTransactionDto(
                x.BtcAmount.Amount,
                x.TransactionHash.Value,
                x.MarketPriceInUsd.Adapt<FiatAmountDto>(),
                x.FiatAmountInUsd.Adapt<FiatAmountDto>(),
                x.Timestamp,
                x.Status,
                x.FromAddress.Value,
                x.ToAddress.Value,
                x.TransactionFee == null ? 0 : x.TransactionFee.Amount,
                x.FiatFee.Adapt<FiatAmountDto>(),
                x.Note,
                x.Type,
                x.BitcoinWalletId.Value
            ));
    }
}