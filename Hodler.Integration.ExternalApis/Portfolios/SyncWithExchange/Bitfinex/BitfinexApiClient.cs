using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bitfinex;

public class BitfinexApiClient : CcxtExchangeApiClientBase
{
    public BitfinexApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.Bitfinex, ApiKeyName.Bitfinex)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new bitfinex();
    }
}
