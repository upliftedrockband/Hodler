using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Integration.ExternalApis;
using Hodler.Integration.ExternalApis.BitcoinPrices.HistoricalBitcoinPrice.CoinGecko;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.ApiService.Tests.BitcoinPrices;

public class HistoricalPriceClientRegistrationTests
{
    [Fact]
    public void AddExternalApis_ResolvesTheKeylessCoinGeckoClientForHistoricalPrices()
    {
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddSingleton<IConfiguration>(new ConfigurationBuilder().Build());

        services.AddExternalApis();

        using var provider = services.BuildServiceProvider();
        using var scope = provider.CreateScope();

        var client = scope.ServiceProvider.GetRequiredService<IHistoricalBitcoinPriceApiClient>();

        Assert.IsType<CoinGeckoApiClient>(client);
    }
}
