using Hodler.Application.BitcoinPrices.Services;
using Hodler.Application.Portfolios.Services;
using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Application.Portfolios.Services.SyncWithExchange;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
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
        services.AddScoped<IBitcoinBlockchainService, BitcoinBlockchainService>();

        services.AddScoped<IHistoricalBitcoinPriceProvider, HistoricalBitcoinPriceProvider>();

        services
            .AddKeyedScoped<IPortfolioSyncService, BitPandaPortfolioSyncService>(CryptoExchangeName.BitPanda)
            .AddKeyedScoped<IPortfolioSyncService, KrakenPortfolioSyncService>(CryptoExchangeName.Kraken);

        // Register generic portfolio sync services for newly supported exchanges
        // These use placeholder implementations that will need to be replaced with
        // exchange-specific implementations following the Kraken/BitPanda pattern
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.Binance);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.Coinbase);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.Bybit);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.OKX);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.Bitfinex);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.KuCoin);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.GateIo);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.HTX);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.Bitget);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.MEXC);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.CryptoCom);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.BingX);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.BitMart);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.WhiteBit);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.CoinEx);
        RegisterGenericPortfolioSyncService(services, CryptoExchangeName.Upbit);

        return services;
    }

    private static void RegisterGenericPortfolioSyncService(
        IServiceCollection services,
        CryptoExchangeName exchangeName
    )
    {
        services.AddKeyedScoped<IPortfolioSyncService>(
            exchangeName,
            (sp, key) => new GenericPortfolioSyncService(
                exchangeName,
                sp.GetRequiredService<ICryptoExchangeApiClient>(),
                sp.GetRequiredService<IPortfolioQueryService>(),
                sp.GetRequiredService<IPortfolioRepository>()
            )
        );
    }
}