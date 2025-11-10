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

        // Register portfolio sync services for all supported exchanges using factory pattern
        RegisterExchangeSyncService(services, CryptoExchangeName.Binance, "BinanceApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.Coinbase, "CoinbaseApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.Bybit, "BybitApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.OKX, "OKXApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.Bitfinex, "BitfinexApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.KuCoin, "KuCoinApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.GateIo, "GateIoApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.HTX, "HTXApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.Bitget, "BitgetApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.MEXC, "MEXCApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.CryptoCom, "CryptoComApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.BingX, "BingXApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.BitMart, "BitMartApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.WhiteBit, "WhiteBitApiClient");
        RegisterExchangeSyncService(services, CryptoExchangeName.CoinEx, "CoinExApiClient");
        // Note: Upbit is not yet supported in CryptoClients.Net v3.8.0

        return services;
    }

    private static void RegisterExchangeSyncService(
        IServiceCollection services,
        CryptoExchangeName exchangeName,
        string apiClientTypeName
    )
    {
        services.AddKeyedScoped<IPortfolioSyncService>(
            exchangeName,
            (sp, key) =>
            {
                // Resolve the API client by looking for any registered ICryptoExchangeApiClient with matching type name
                var apiClient = sp.GetServices<ICryptoExchangeApiClient>()
                    .FirstOrDefault(c => c.GetType().Name == apiClientTypeName);
                
                if (apiClient == null)
                {
                    // Fallback: try to get it directly from the service provider
                    var clientType = AppDomain.CurrentDomain.GetAssemblies()
                        .SelectMany(a => a.GetTypes())
                        .FirstOrDefault(t => t.Name == apiClientTypeName && typeof(ICryptoExchangeApiClient).IsAssignableFrom(t));
                    
                    if (clientType != null)
                    {
                        apiClient = (ICryptoExchangeApiClient)sp.GetService(clientType)!;
                    }
                }
                
                return new GenericPortfolioSyncService(
                    exchangeName,
                    apiClient!,
                    sp.GetRequiredService<IPortfolioQueryService>(),
                    sp.GetRequiredService<IPortfolioRepository>()
                );
            }
        );
    }
}