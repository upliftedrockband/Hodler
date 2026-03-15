using Hodler.Integration.Repositories.Portfolios.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Hodler.Integration.Repositories.Portfolios.Context;

public class ConnectedExchangeConfiguration : IEntityTypeConfiguration<ConnectedExchange>
{
    public void Configure(EntityTypeBuilder<ConnectedExchange> builder)
    {
        builder.HasKey(x => x.ConnectedExchangeId);

        builder
            .Property(x => x.ConnectedExchangeId)
            .ValueGeneratedNever()
            .HasDefaultValueSql(SqlFunctions.NewGuid);

        builder.Property(x => x.ConnectedExchangeId)
            .IsRequired()
            .ValueGeneratedNever();

        builder
            .HasIndex(x => new
            {
                x.PortfolioId,
                ExchangeName = x.ExchangeNameId
            })
            .IsUnique();

        builder.Property(x => x.ExchangeNameId)
            .IsRequired();

        builder.Property(x => x.ConnectedSince)
            .IsRequired();

        builder.Property(x => x.LastSynced)
            .IsRequired(false);

        builder
            .HasOne(x => x.Portfolio)
            .WithMany(x => x.ConnectedExchanges)
            .HasForeignKey(x => x.PortfolioId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}