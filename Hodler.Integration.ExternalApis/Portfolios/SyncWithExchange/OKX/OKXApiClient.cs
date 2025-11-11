using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.OKX;

public class OKXApiClient : CcxtExchangeApiClientBase
{
    public OKXApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.OKX, ApiKeyName.OKX)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new okx();
    }
}
