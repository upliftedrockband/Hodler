using Hodler.Integration.Repositories.Portfolios.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Hodler.Integration.Repositories.Portfolios.Context;

public class BlockchainTransactionConfiguration : IEntityTypeConfiguration<BlockchainTransaction>
{
    public void Configure(EntityTypeBuilder<BlockchainTransaction> builder)
    {
        // The same on-chain transaction can belong to wallets in different portfolios (for
        // example the same address imported twice, or a self-transfer between two connected
        // wallets), so the hash is only unique within a wallet.
        builder.HasKey(x => new { x.BitcoinWalletId, x.TransactionHash });

        builder
            .Property(x => x.TransactionId)
            .HasDefaultValueSql(SqlFunctions.NewGuid);

        builder
            .HasIndex(
                nameof(BlockchainTransaction.Timestamp),
                nameof(BlockchainTransaction.Type),
                nameof(BlockchainTransaction.FiatValueInUsd),
                nameof(BlockchainTransaction.BtcAmount),
                nameof(BlockchainTransaction.FromAddress),
                nameof(BlockchainTransaction.ToAddress),
                nameof(BlockchainTransaction.Status)
            );

    }
}