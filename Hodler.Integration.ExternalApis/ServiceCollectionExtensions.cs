using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Integration.ExternalApis.MarketFeeds;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Integration.ExternalApis.BitcoinNews;
using Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinGecko;
using Hodler.Integration.ExternalApis.BitcoinPrices.MarketSentiment;
using Hodler.Integration.ExternalApis.Caching;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitPanda;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Kraken;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Shared;
using Hodler.Domain.Users.Services;
using Kraken.Net.Interfaces.Clients;
using Mapster;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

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

        // Every supported exchange backed by CryptoClients.Net except Kraken, which
        // has a dedicated ledger import. The client is keyed by the exchange so the
        // application layer can resolve the matching portfolio sync service.
        foreach (var exchange in CryptoExchanges.Supported.Where(candidate =>
                     candidate.UsesCryptoClients && candidate.Name != CryptoExchangeName.Kraken))
        {
            services.AddKeyedTransient<ISyncTransactionsApiClient>(
                exchange.Name,
                (provider, _) =>
                    new SharedCryptoExchangeApiClient(
                        exchange,
                        provider.GetRequiredService<IUserSettingsQueryService>(),
                        provider.GetRequiredService<LazyCryptoClients>().RestClient,
                        provider.GetRequiredService<ILogger<SharedCryptoExchangeApiClient>>()
                    )
            );
        }

        services.AddTransient<IHistoricalBitcoinPriceApiClient, CoinGeckoApiClient>();
        services.AddHttpClient(CoinGeckoApiClient.HttpClientName, client =>
            client.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Hodler/1.0 (+https://github.com/upliftedrockband/hodler)"
            )
        );
        // Both optional feeds go through a runtime gate: the administrator can switch them off
        // and on from the settings screen without a restart.
        services.AddTransient<AlternativeMeMarketSentimentProvider>();
        services.AddTransient<IMarketSentimentProvider>(provider => new GatedMarketSentimentProvider(
            provider.GetRequiredService<AlternativeMeMarketSentimentProvider>(),
            provider.GetRequiredService<MarketFeedsSwitch>()));
        // Exchange clients are built on the first exchange sync, not at startup (see LazyCryptoClients).
        services.AddSingleton<LazyCryptoClients>();
        services.AddTransient<IKrakenRestClient>(provider => provider.GetRequiredService<LazyCryptoClients>().Kraken);

        // The news provider holds the refresh gate and the parsed-list cache, so
        // the background refresh and request handlers must share one instance.
        services.AddHttpClient(BitcoinNewsProvider.HttpClientName, client =>
            client.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Hodler/1.0 (+https://github.com/upliftedrockband/hodler)"
            )
        );
        services.AddSingleton<BitcoinNewsProvider>();
        services.AddSingleton<IBitcoinNewsProvider>(provider => new GatedBitcoinNewsProvider(
            provider.GetRequiredService<BitcoinNewsProvider>(),
            provider.GetRequiredService<MarketFeedsSwitch>()));

        services.AddHttpClient(AlternativeMeMarketSentimentProvider.HttpClientName);

        return services;
    }
}
