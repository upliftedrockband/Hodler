using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Integration.ExternalApis.BitcoinNews;
using Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinGecko;
using Hodler.Integration.ExternalApis.BitcoinPrices.MarketSentiment;
using Hodler.Integration.ExternalApis.Caching;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitPanda;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Kraken;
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
        // Each BitPanda sync gets its own client so the user's API key can be set on
        // that instance without mutating a shared HttpClient.
        services.AddHttpClient(BitPandaSpotApiClient.HttpClientName, client =>
            client.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Hodler/1.0 (+https://github.com/upliftedrockband/hodler)"
            )
        );
        services.AddTransient<IKrakenApiClient, KrakenApiClient>();
        services.AddTransient<IHistoricalBitcoinPriceApiClient, CoinGeckoApiClient>();
        services.AddHttpClient(CoinGeckoApiClient.HttpClientName, client =>
            client.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Hodler/1.0 (+https://github.com/upliftedrockband/hodler)"
            )
        );
        services.AddTransient<IMarketSentimentProvider, AlternativeMeMarketSentimentProvider>();
        services.AddCryptoClients();

        // The news provider holds the refresh gate and the parsed-list cache, so
        // the background refresh and request handlers must share one instance.
        services.AddHttpClient(BitcoinNewsProvider.HttpClientName, client =>
            client.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Hodler/1.0 (+https://github.com/upliftedrockband/hodler)"
            )
        );
        services.AddSingleton<BitcoinNewsProvider>();
        services.AddSingleton<IBitcoinNewsProvider>(
            provider => provider.GetRequiredService<BitcoinNewsProvider>()
        );

        services.AddHttpClient(AlternativeMeMarketSentimentProvider.HttpClientName);

        return services;
    }
}
