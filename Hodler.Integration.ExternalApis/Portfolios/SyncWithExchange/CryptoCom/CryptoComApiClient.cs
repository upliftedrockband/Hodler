using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.CryptoCom;

public class CryptoComApiClient : CcxtExchangeApiClientBase
{
    public CryptoComApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.CryptoCom, ApiKeyName.CryptoCom)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new cryptocom();
    }
}
