using Hodler.Integration.Repositories.Outbox.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Hodler.Integration.Repositories.Outbox.Context;

public class OutboxMessageConfiguration : IEntityTypeConfiguration<OutboxMessage>
{
    public void Configure(EntityTypeBuilder<OutboxMessage> builder)
    {
        builder.HasKey(x => x.Id);

        builder
            .Property(x => x.Id)
            .ValueGeneratedNever()
            .HasDefaultValueSql(SqlFunctions.NewGuid);

        builder
            .Property(x => x.EventType)
            .IsRequired()
            .HasMaxLength(512);

        builder
            .Property(x => x.Payload)
            .IsRequired();

        builder
            .Property(x => x.OccurredOn)
            .IsRequired();

        builder
            .HasIndex(x => x.ProcessedOn)
            .HasFilter("\"ProcessedOn\" IS NULL");
    }
}