using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Bitget;

public class BitgetApiClient : CcxtExchangeApiClientBase
{
    public BitgetApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.Bitget, ApiKeyName.Bitget)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new bitget();
    }
}
