using Hodler.Integration.Repositories.Portfolios.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Hodler.Integration.Repositories.Portfolios.Context;

public class BitcoinWalletConfiguration : IEntityTypeConfiguration<BitcoinWallet>
{
    public void Configure(EntityTypeBuilder<BitcoinWallet> builder)
    {
        builder.HasKey(x => x.BitcoinWalletId);

        builder
            .Property(x => x.BitcoinWalletId)
            .ValueGeneratedNever()
            .HasDefaultValueSql(SqlFunctions.NewGuid);

        builder
            .Property(x => x.Addresses)
            .HasColumnType("text[]")
            .IsRequired();

        builder
            .Property(x => x.Descriptor)
            .HasColumnType("text");

        builder
            .HasOne(x => x.Portfolio)
            .WithMany(x => x.BitcoinWallets)
            .HasForeignKey(x => x.PortfolioId)
            .OnDelete(DeleteBehavior.Cascade);

        builder
            .HasMany(x => x.BlockchainTransactions)
            .WithOne(x => x.BitcoinWallet)
            .HasForeignKey(x => x.BitcoinWalletId)
            .OnDelete(DeleteBehavior.Cascade);

    }
}