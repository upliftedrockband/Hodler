using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Tests.Shared;

public class FiatCurrencyTests
{
    [Theory]
    [InlineData("NOK", 9)]
    [InlineData("RON", 10)]
    [InlineData("SEK", 15)]
    [InlineData("DKK", 17)]
    public void GetByTickerAndId_ResolveTheSameCurrency(string ticker, int id)
    {
        // Act
        var byTicker = FiatCurrency.GetByTicker(ticker);
        var byId = FiatCurrency.GetById(id);

        // Assert
        Assert.Equal(ticker, byTicker.Ticker);
        Assert.Equal(id, byTicker.Id);
        Assert.Equal(byTicker, byId);
    }

    [Fact]
    public void SupportedFiatCurrencies_AreUniqueAndResolvable()
    {
        // Act
        var currencies = IFiatAmountCatalog.SupportedFiatCurrencies;

        // Assert
        Assert.Equal(currencies.Count, currencies.Select(currency => currency.Id).Distinct().Count());
        Assert.Equal(currencies.Count, currencies.Select(currency => currency.Ticker).Distinct().Count());
        Assert.All(
            currencies,
            currency =>
            {
                Assert.Same(currency, FiatCurrency.GetById(currency.Id));
                Assert.Same(currency, FiatCurrency.GetByTicker(currency.Ticker));
            }
        );
    }
}
