using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.BitMart;

public class BitMartApiClient : CcxtExchangeApiClientBase
{
    public BitMartApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.BitMart, ApiKeyName.BitMart)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new bitmart();
    }
}
