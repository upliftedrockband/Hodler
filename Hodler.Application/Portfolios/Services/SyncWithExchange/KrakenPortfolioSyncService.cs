using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;

namespace Hodler.Application.Portfolios.Services.SyncWithExchange;

public class KrakenPortfolioSyncService : PortfolioSyncServiceBase
{
    public KrakenPortfolioSyncService(
        IKrakenApiClient krakenApiClient,
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider
    ) : base(
        krakenApiClient,
        portfolioQueryService,
        portfolioRepository,
        historicalBitcoinPriceProvider,
        CryptoExchangeName.Kraken
    )
    {
    }
}