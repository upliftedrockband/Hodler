using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;

namespace Hodler.Application.Portfolios.Services.SyncWithExchange;

public class BitPandaPortfolioSyncService : PortfolioSyncServiceBase
{
    public BitPandaPortfolioSyncService(
        IBitPandaSpotApiClient bitPandaSpotApiClient,
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider
    ) : base(
        bitPandaSpotApiClient,
        portfolioQueryService,
        portfolioRepository,
        historicalBitcoinPriceProvider,
        CryptoExchangeName.BitPanda
    )
    {
    }
}