using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Binance;

public class BinanceApiClient : CcxtExchangeApiClientBase
{
    public BinanceApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.Binance, ApiKeyName.Binance)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new binance();
    }

    protected override string[] GetBitcoinTradingPairs()
    {
        // Binance supports many BTC pairs
        return new[]
        {
            "BTC/USDT", "BTC/BUSD", "BTC/USDC", "BTC/EUR",
            "BTC/GBP", "BTC/TRY", "BTC/BRL", "BTC/AUD",
            "BTC/TUSD", "BTC/DAI"
        };
    }
}
