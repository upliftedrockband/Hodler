using ccxt;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common;
using Microsoft.Extensions.Caching.Distributed;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.CoinEx;

public class CoinExApiClient : CcxtExchangeApiClientBase
{
    public CoinExApiClient(
        IDistributedCache cache,
        IUserSettingsQueryService userSettingsQueryService
    ) : base(cache, userSettingsQueryService, CryptoExchangeName.CoinEx, ApiKeyName.CoinEx)
    {
    }

    protected override Exchange CreateExchangeInstance()
    {
        return new coinex();
    }
}
