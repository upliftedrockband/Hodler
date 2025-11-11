using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.GateIo;

public class GateIoApiClient : CcxtExchangeApiClientBase
{
    public GateIoApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.GateIo, ApiKeyName.GateIo)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new gateio();
    }
}
