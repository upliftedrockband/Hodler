using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using Hodler.Integration.Repositories.Portfolios.Context;

namespace Hodler.Integration.Repositories.Portfolios.Factories;

public class PortfolioDbContextFactory : IDesignTimeDbContextFactory<PortfolioDbContext>
{
    public PortfolioDbContext CreateDbContext(string[] args)
    {
        var connectionString = Environment.GetEnvironmentVariable("HODLER_DB_CONNECTION")
            ?? "Host=localhost;Database=hodler-db;Username=postgres;Password=postgres";

        var optionsBuilder = new DbContextOptionsBuilder<PortfolioDbContext>();
        optionsBuilder.UseNpgsql(connectionString,
            ob => ob.MigrationsAssembly(typeof(PortfolioDbContext).Assembly.GetName().Name));

        return new PortfolioDbContext(optionsBuilder.Options);
    }
}
