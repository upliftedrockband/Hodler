using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.WhiteBit;

public class WhiteBitApiClient : CcxtExchangeApiClientBase
{
    public WhiteBitApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.WhiteBit, ApiKeyName.WhiteBit)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new whitebit();
    }
}
