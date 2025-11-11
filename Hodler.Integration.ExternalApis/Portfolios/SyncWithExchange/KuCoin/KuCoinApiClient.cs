using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.KuCoin;

public class KuCoinApiClient : CcxtExchangeApiClientBase
{
    public KuCoinApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.KuCoin, ApiKeyName.KuCoin)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new kucoin();
    }
}
