using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BingX;

public class BingXApiClient : CcxtExchangeApiClientBase
{
    public BingXApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.BingX, ApiKeyName.BingX)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new bingx();
    }
}
