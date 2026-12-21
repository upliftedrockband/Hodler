using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Ports;
using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories.BitcoinPrices.Repositories;
using Hodler.Integration.Repositories.BitcoinPrices.Seed;
using Hodler.Integration.Repositories.Migrations;
using Hodler.Integration.Repositories.Outbox;
using Hodler.Integration.Repositories.Portfolios.Repositories;
using Hodler.Integration.Repositories.Users.Repositories;
using Mapster;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Integration.Repositories;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddRepositories(this IServiceCollection services)
    {
        TypeAdapterConfig.GlobalSettings.Scan(typeof(ServiceCollectionExtensions).Assembly);

        services.AddScoped<IPortfolioRepository, PortfolioRepository>();
        services.AddScoped<IBitcoinPriceRepository, BitcoinPriceRepository>();
        services.AddScoped<BitcoinPriceSeedImporter>();
        services.AddScoped<UserRepository>();
        services.AddScoped<IUserRepository>(sp => sp.GetRequiredService<UserRepository>());
        services.AddScoped<IUserAuthRepository>(sp => sp.GetRequiredService<UserRepository>());
        services.AddScoped<IUserRegistry>(sp => sp.GetRequiredService<UserRepository>());
        services.AddScoped<IUserAdministrationRepository, UserAdministrationRepository>();
        services.AddScoped<IUserDeletionService, UserDeletionService>();
        services.AddScoped<IMarketFeedSettingsStore, MarketFeedSettingsStore>();

        // Database Initialization
        services.AddSingleton<HodlerDbInitializer>();
        services.AddHostedService(sp => sp.GetRequiredService<HodlerDbInitializer>());

        // Transactional Outbox
        services.AddSingleton<OutboxSignal>();
        services.AddScoped<OutboxCommitTracker>();
        services.AddScoped<IQueuedDomainEventStore, OutboxQueuedDomainEventStore>();
        services.AddHostedService<OutboxMessageProcessor>();

        // Transaction management — wraps Portfolio + Outbox contexts in a shared DB transaction
        services.AddScoped<ITransactionService, HodlerTransactionService>();

        return services;
    }
}