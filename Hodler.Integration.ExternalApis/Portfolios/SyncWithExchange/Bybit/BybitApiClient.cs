using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bybit;

public class BybitApiClient : CcxtExchangeApiClientBase
{
    public BybitApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.Bybit, ApiKeyName.Bybit)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new bybit();
    }

    protected override string[] GetBitcoinTradingPairs()
    {
        return new[]
        {
            "BTC/USDT", "BTC/USD", "BTC/EUR"
        };
    }
}
