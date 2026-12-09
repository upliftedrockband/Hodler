using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;

namespace Hodler.Application.Portfolios.Services.SyncWithExchange;

/// <summary>
/// A portfolio sync service for an exchange imported through the shared
/// CryptoClients.Net trade-history API. One instance is registered per exchange
/// and the exchange name is injected by the service registration.
/// </summary>
public class CryptoExchangePortfolioSyncService : PortfolioSyncServiceBase
{
    public CryptoExchangePortfolioSyncService(
        ISyncTransactionsApiClient syncTransactionsApiClient,
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CryptoExchangeName exchangeName
    ) : base(
        syncTransactionsApiClient,
        portfolioQueryService,
        portfolioRepository,
        historicalBitcoinPriceProvider,
        exchangeName
    )
    {
    }
}
