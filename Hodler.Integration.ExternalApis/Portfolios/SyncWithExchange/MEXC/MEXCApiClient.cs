using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.MEXC;

public class MEXCApiClient : CcxtExchangeApiClientBase
{
    public MEXCApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.MEXC, ApiKeyName.MEXC)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new mexc();
    }
}
