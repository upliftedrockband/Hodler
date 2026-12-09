using Hodler.Domain.CryptoExchanges.Models;
using ExchangeCatalog = Hodler.Domain.CryptoExchanges.Models.CryptoExchanges;

namespace Hodler.Domain.Tests.CryptoExchanges.Models;

public class CryptoExchangesCatalogTests
{
    [Fact]
    public void EveryExchangeValue_HasACatalogEntry()
    {
        var declared = Enum.GetValues<CryptoExchangeName>()
            .Where(name => name != CryptoExchangeName.Unknown)
            .ToList();

        Assert.Equal(declared.Count, ExchangeCatalog.All.Count);

        foreach (var name in declared)
        {
            Assert.True(ExchangeCatalog.TryGet(name, out var exchange), $"{name} has no catalog entry.");
            Assert.Equal(name, exchange!.Name);
        }
    }

    [Fact]
    public void EveryExchangeValue_HasTheMatchingCredentialSlot()
    {
        foreach (var exchange in ExchangeCatalog.All)
        {
            Assert.Equal((int)exchange.Name, (int)exchange.ApiKeyName);
        }
    }

    [Fact]
    public void ExchangesWhoseHistoryCannotBeImported_AreNotSupported()
    {
        // The shared spot API cannot return these exchanges' trade history, so
        // Hodler must never offer them as a connectable source.
        var unsupportedNames = new[]
        {
            CryptoExchangeName.OKX,
            CryptoExchangeName.BitMEX,
            CryptoExchangeName.CoinEx
        };

        foreach (var name in unsupportedNames)
        {
            var exchange = ExchangeCatalog.Get(name);

            Assert.False(exchange.IsSupported, $"{name} is offered but cannot be imported.");
            Assert.DoesNotContain(exchange, ExchangeCatalog.Supported);
        }

        Assert.Equal(
            ExchangeCatalog.All.Count(exchange => exchange.IsSupported),
            ExchangeCatalog.Supported.Count
        );
        Assert.All(ExchangeCatalog.Supported, exchange => Assert.True(exchange.IsSupported));
    }

    [Fact]
    public void OnlyExchangesWithACryptoClientsLibrary_AreImportedThroughIt()
    {
        // BitPanda has a bespoke API and no shared-library name.
        Assert.False(ExchangeCatalog.BitPanda.UsesCryptoClients);
        Assert.Equal(string.Empty, ExchangeCatalog.BitPanda.LibraryName);

        foreach (var exchange in ExchangeCatalog.All.Where(x => x.UsesCryptoClients))
        {
            Assert.False(string.IsNullOrWhiteSpace(exchange.LibraryName));
        }
    }

    [Theory]
    [InlineData("Kucoin")]
    [InlineData("OKX")]
    [InlineData("Bitget")]
    [InlineData("BitMart")]
    [InlineData("DeepCoin")]
    public void ExchangesWithAMemo_RequireAPassphrase(string exchangeName)
    {
        var name = Enum.Parse<CryptoExchangeName>(exchangeName);

        Assert.True(ExchangeCatalog.Get(name).RequiresPassphrase);
    }

    [Theory]
    [InlineData("Toobit")]
    [InlineData("Binance")]
    [InlineData("Bybit")]
    [InlineData("Kraken")]
    public void ExchangesWithoutAMemo_DoNotRequireAPassphrase(string exchangeName)
    {
        var name = Enum.Parse<CryptoExchangeName>(exchangeName);

        Assert.False(ExchangeCatalog.Get(name).RequiresPassphrase);
    }

    [Theory]
    [InlineData("CryptoCom", ApiKeyName.CryptoCom)]
    [InlineData("Crypto.com", ApiKeyName.CryptoCom)]
    [InlineData("binance", ApiKeyName.Binance)]
    [InlineData("Binance", ApiKeyName.Binance)]
    [InlineData("Gate.io", ApiKeyName.GateIo)]
    [InlineData("XT", ApiKeyName.XT)]
    public void TryParseApiKeyName_AcceptsEnumMembersAndDisplayNames(
        string value,
        ApiKeyName expected
    )
    {
        Assert.True(ExchangeCatalog.TryParseApiKeyName(value, out var parsed));
        Assert.Equal(expected, parsed);
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("NotAnExchange")]
    [InlineData("99")]
    public void TryParseApiKeyName_RejectsUnknownNames(string value)
    {
        Assert.False(ExchangeCatalog.TryParseApiKeyName(value, out _));
    }
}
