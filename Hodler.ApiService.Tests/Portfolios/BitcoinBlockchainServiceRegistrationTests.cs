using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitcoinBlockchainServiceRegistrationTests
{
    [Fact]
    public void ServiceProvider_CanConstructTheBlockchainServiceWithTheDefaultEndpoint()
    {
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddSingleton(new HttpClient());
        services.AddSingleton<IHistoricalBitcoinPriceProvider, StubPriceProvider>();
        services.AddScoped<IBitcoinBlockchainService, BitcoinBlockchainService>();

        using var provider = services.BuildServiceProvider();
        using var scope = provider.CreateScope();

        var service = scope.ServiceProvider.GetRequiredService<IBitcoinBlockchainService>();

        Assert.IsType<BitcoinBlockchainService>(service);
    }

    private sealed class StubPriceProvider : IHistoricalBitcoinPriceProvider
    {
        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IBitcoinPrice>(new StubPrice(date, fiatCurrency));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        ) => Task.FromResult(new Dictionary<DateOnly, IBitcoinPrice>());

        private sealed record StubPrice(DateOnly Date, FiatCurrency Currency) : IBitcoinPrice
        {
            public FiatAmount Price => new(50_000m, Currency);
            public FiatAmount? Open => null;
            public FiatAmount? High => null;
            public FiatAmount? Low => null;
            public FiatAmount Close => new(50_000m, Currency);
            public FiatAmount? Volume => null;

            public bool Equals(IBitcoinPrice? other) =>
                other is not null && Date == other.Date && Equals(Currency, other.Currency);

            public void OnBeforeStore()
            {
            }

            public void OnAfterStore()
            {
            }

            public DomainEventQueue DomainEventQueue { get; } = new();
        }
    }
}
