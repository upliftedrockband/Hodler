using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using Hodler.Integration.Repositories.Users.Context;

namespace Hodler.Integration.Repositories.Users.Factories;

public class UserDbContextFactory : IDesignTimeDbContextFactory<UserDbContext>
{
    public UserDbContext CreateDbContext(string[] args)
    {
        var connectionString = Environment.GetEnvironmentVariable("HODLER_DB_CONNECTION")
            ?? "Host=localhost;Database=hodler-db;Username=postgres;Password=postgres";

        var optionsBuilder = new DbContextOptionsBuilder<UserDbContext>();
        optionsBuilder.UseNpgsql(connectionString,
            ob => ob.MigrationsAssembly(typeof(UserDbContext).Assembly.GetName().Name));

        return new UserDbContext(optionsBuilder.Options);
    }
}
