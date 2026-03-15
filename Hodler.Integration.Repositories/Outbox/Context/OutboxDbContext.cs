using Hodler.Integration.Repositories.Outbox.Entities;
using Microsoft.EntityFrameworkCore;

namespace Hodler.Integration.Repositories.Outbox.Context;

public class OutboxDbContext(DbContextOptions<OutboxDbContext> options) : DbContext(options)
{
    public DbSet<OutboxMessage> OutboxMessages => Set<OutboxMessage>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.ApplyConfiguration(new OutboxMessageConfiguration());
    }
}
