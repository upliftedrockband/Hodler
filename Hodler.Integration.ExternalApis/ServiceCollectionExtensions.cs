using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinDesk;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Binance;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BingX;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bitfinex;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bitget;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitMart;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitPanda;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bybit;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.CoinEx;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Coinbase;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.CryptoCom;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.GateIo;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.HTX;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Kraken;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.KuCoin;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.MEXC;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.OKX;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.WhiteBit;
using Mapster;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Integration.ExternalApis;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddExternalApis(this IServiceCollection services)
    {
        TypeAdapterConfig.GlobalSettings.Scan(typeof(ServiceCollectionExtensions).Assembly);

        services.AddTransient<ICurrentBitcoinPriceProvider, BitPandaCurrentBitcoinPriceProvider>();
        services.AddTransient<IBitPandaTickerApiClient, BitPandaSpotTickerApiClient>();
        services.AddTransient<IBitPandaSpotApiClient, BitPandaSpotApiClient>();
        services.AddTransient<IKrakenApiClient, KrakenApiClient>();
        services.AddTransient<ICoinDeskApiClient, CoinDeskApiClient>();
        
        // Register exchange API clients (both as concrete type and interface)
        services.AddTransient<BinanceApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, BinanceApiClient>();
        
        services.AddTransient<CoinbaseApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, CoinbaseApiClient>();
        
        services.AddTransient<BybitApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, BybitApiClient>();
        
        services.AddTransient<OKXApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, OKXApiClient>();
        
        services.AddTransient<BitfinexApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, BitfinexApiClient>();
        
        services.AddTransient<KuCoinApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, KuCoinApiClient>();
        
        services.AddTransient<GateIoApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, GateIoApiClient>();
        
        services.AddTransient<HTXApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, HTXApiClient>();
        
        services.AddTransient<BitgetApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, BitgetApiClient>();
        
        services.AddTransient<MEXCApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, MEXCApiClient>();
        
        services.AddTransient<CryptoComApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, CryptoComApiClient>();
        
        services.AddTransient<BingXApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, BingXApiClient>();
        
        services.AddTransient<BitMartApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, BitMartApiClient>();
        
        services.AddTransient<WhiteBitApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, WhiteBitApiClient>();
        
        services.AddTransient<CoinExApiClient>();
        services.AddTransient<ICryptoExchangeApiClient, CoinExApiClient>();
        
        services.AddCryptoClients();

        return services;
    }
}