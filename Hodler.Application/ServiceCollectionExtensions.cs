using System.Reflection;
using Hodler.Application.BitcoinPrices.Services;
using Hodler.Application.Portfolios.Services;
using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Application.Portfolios.Services.SyncWithExchange;
using Hodler.Application.Users.Services;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Mapster;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddMapster();

        var assembly = typeof(ServiceCollectionExtensions).Assembly;
        TypeAdapterConfig.GlobalSettings.Scan(assembly);

        services.AddMediatR(cfg => { cfg.RegisterServicesFromAssembly(assembly); });

        services.AddScoped<IPortfolioQueryService, PortfolioQueryService>();
        services.AddScoped<IPortfolioCommandService, PortfolioCommandService>();
        services.AddScoped<BitcoinWalletSyncRunner>();
        services.AddScoped<IBitcoinBlockchainService, BitcoinBlockchainService>();
        services.AddScoped<IAuthTokenIssuer, AuthTokenIssuer>();
        services.AddScoped<IRegistrationStatusProvider, RegistrationStatusProvider>();
        services.AddSingleton<Hodler.Domain.BitcoinPrices.Models.MarketFeedsSwitch>();
        services.AddScoped<IPortfolioBackupEncryptionService, PortfolioBackupEncryptionService>();

        services.AddScoped<IHistoricalBitcoinPriceProvider, HistoricalBitcoinPriceProvider>();

        services.AddDomainEventHandlers(assembly);

        services
            .AddKeyedScoped<IPortfolioSyncService, BitPandaPortfolioSyncService>(CryptoExchangeName.BitPanda)
            .AddKeyedScoped<IPortfolioSyncService, KrakenPortfolioSyncService>(CryptoExchangeName.Kraken);

        // Every other supported CryptoClients-backed exchange shares one generic
        // sync service. The keyed client is registered by the integration layer.
        foreach (var exchange in CryptoExchanges.Supported.Where(candidate =>
                     candidate.UsesCryptoClients && candidate.Name != CryptoExchangeName.Kraken))
        {
            services.AddKeyedScoped<IPortfolioSyncService>(
                exchange.Name,
                (provider, _) =>
                    new CryptoExchangePortfolioSyncService(
                        provider.GetRequiredKeyedService<ISyncTransactionsApiClient>(exchange.Name),
                        provider.GetRequiredService<IPortfolioQueryService>(),
                        provider.GetRequiredService<IPortfolioRepository>(),
                        provider.GetRequiredService<IHistoricalBitcoinPriceProvider>(),
                        exchange.Name
                    )
            );
        }

        return services;
    }

    /// <summary>
    /// Scans the specified assembly for implementations of IDomainEventHandler and registers them with the DI container.
    /// </summary>
    /// <param name="services"> Services container </param>
    /// <param name="assembly"> Assembly containing implementations of IDomainEventHandler</param>
    /// <returns></returns>
    private static IServiceCollection AddDomainEventHandlers(
        this IServiceCollection services,
        Assembly assembly
    )
    {
        var handlerInterfaceType = typeof(IDomainEventHandler<>);

        var handlerTypes = assembly.GetTypes()
            .Where(t => t is { IsAbstract: false, IsInterface: false })
            .SelectMany(t => t.GetInterfaces()
                .Where(i => i.IsGenericType && i.GetGenericTypeDefinition() == handlerInterfaceType)
                .Select(i => new { InterfaceType = i, ImplementationType = t })
            );

        foreach (var handler in handlerTypes)
        {
            services.AddScoped(handler.InterfaceType, handler.ImplementationType);
        }

        return services;
    }
}