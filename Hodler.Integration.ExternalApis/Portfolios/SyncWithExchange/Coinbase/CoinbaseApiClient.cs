using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Coinbase;

public class CoinbaseApiClient : CcxtExchangeApiClientBase
{
    public CoinbaseApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.Coinbase, ApiKeyName.Coinbase)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new coinbase();
    }

    protected override string[] GetBitcoinTradingPairs()
    {
        return new[]
        {
            "BTC/USD", "BTC/EUR", "BTC/GBP", "BTC/USDT"
        };
    }
}
