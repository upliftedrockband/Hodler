using CryptoExchange.Net.SharedApis;
using CryptoClients.Net.Interfaces;
using Hodler.Domain.CryptoExchanges.Failures;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Shared;
using Microsoft.Extensions.Logging;
using TransactionType = Hodler.Domain.Portfolios.Models.Transactions.TransactionType;

namespace Hodler.ApiService.Tests.Portfolios;

public class SharedCryptoExchangeApiClientTests
{
    private static readonly DateTime Timestamp = new(2025, 1, 1, 12, 0, 0, DateTimeKind.Utc);

    [Fact]
    public async Task GetTransactionsAsync_RefusesAnExchangeWhoseHistoryCannotBeImported()
    {
        var client = new SharedCryptoExchangeApiClient(
            CryptoExchanges.OKX,
            Mock.Of<IUserSettingsQueryService>(),
            Mock.Of<IExchangeRestClient>(),
            Mock.Of<ILogger<SharedCryptoExchangeApiClient>>()
        );

        var exception = await Assert.ThrowsAnyAsync<DomainException>(() =>
            client.GetTransactionsAsync(new UserId(Guid.NewGuid()))
        );

        Assert.Equal(nameof(CryptoExchangeNotSupportedFailure), exception.Failure.Code);
        Assert.Contains("OKX", exception.Failure.Message);
    }

    [Fact]
    public void MapTrade_BitcoinBaseBuy_UsesTheQuoteCurrencyAndQuantity()
    {
        // Arrange
        var symbol = Spot("BTC", "USDT");
        var trade = Trade(SharedOrderSide.Buy, quantity: 0.5m, price: 40_000m);

        // Act
        var transaction = SharedCryptoExchangeApiClient.MapTrade(
            CryptoExchangeName.Binance,
            symbol,
            trade
        );

        // Assert
        Assert.NotNull(transaction);
        Assert.Equal(TransactionType.Buy, transaction.Type);
        Assert.Equal(0.5m, transaction.BtcAmount.Amount);
        Assert.Equal(20_000m, transaction.FiatAmount.Amount);
        Assert.Equal(FiatCurrency.UsDollar.Id, transaction.FiatAmount.FiatCurrency.Id);
        Assert.Equal(40_000m, transaction.MarketPrice.Amount);
        Assert.True(transaction.TransactionSource.IsCryptoExchange(CryptoExchangeName.Binance));
    }

    [Fact]
    public void MapTrade_BitcoinBaseSell_KeepsTheSellDirection()
    {
        var transaction = SharedCryptoExchangeApiClient.MapTrade(
            CryptoExchangeName.Bybit,
            Spot("BTC", "EUR"),
            Trade(SharedOrderSide.Sell, quantity: 0.25m, price: 30_000m)
        );

        Assert.NotNull(transaction);
        Assert.Equal(TransactionType.Sell, transaction.Type);
        Assert.Equal(0.25m, transaction.BtcAmount.Amount);
        Assert.Equal(7_500m, transaction.FiatAmount.Amount);
        Assert.Equal(FiatCurrency.Euro.Id, transaction.FiatAmount.FiatCurrency.Id);
    }

    [Fact]
    public void MapTrade_BitcoinQuote_ConvertsTheBaseAmountIntoBitcoin()
    {
        // Buying 40,000 USDT for 1 BTC is a sale of Bitcoin for the portfolio.
        var transaction = SharedCryptoExchangeApiClient.MapTrade(
            CryptoExchangeName.Kraken,
            Spot("USDT", "BTC"),
            Trade(SharedOrderSide.Buy, quantity: 40_000m, price: 0.000025m)
        );

        Assert.NotNull(transaction);
        Assert.Equal(TransactionType.Sell, transaction.Type);
        Assert.Equal(1m, transaction.BtcAmount.Amount);
        Assert.Equal(40_000m, transaction.FiatAmount.Amount);
        Assert.Equal(FiatCurrency.UsDollar.Id, transaction.FiatAmount.FiatCurrency.Id);
        Assert.Equal(40_000m, transaction.MarketPrice.Amount);
    }

    [Fact]
    public void MapTrade_BitcoinQuoteSell_IsABitcoinBuy()
    {
        var transaction = SharedCryptoExchangeApiClient.MapTrade(
            CryptoExchangeName.Kraken,
            Spot("EUR", "BTC"),
            Trade(SharedOrderSide.Sell, quantity: 10_000m, price: 0.000025m)
        );

        Assert.NotNull(transaction);
        Assert.Equal(TransactionType.Buy, transaction.Type);
        Assert.Equal(0.25m, transaction.BtcAmount.Amount);
        Assert.Equal(10_000m, transaction.FiatAmount.Amount);
        Assert.Equal(FiatCurrency.Euro.Id, transaction.FiatAmount.FiatCurrency.Id);
    }

    [Fact]
    public void MapTrade_SkipsPairsWithoutAValueableFiatSide()
    {
        var transaction = SharedCryptoExchangeApiClient.MapTrade(
            CryptoExchangeName.Binance,
            Spot("BTC", "ETH"),
            Trade(SharedOrderSide.Buy, quantity: 1m, price: 15m)
        );

        Assert.Null(transaction);
    }

    [Fact]
    public void MapTrade_SkipsTradesWithoutASide()
    {
        var transaction = SharedCryptoExchangeApiClient.MapTrade(
            CryptoExchangeName.Binance,
            Spot("BTC", "USD"),
            Trade(null, quantity: 1m, price: 40_000m)
        );

        Assert.Null(transaction);
    }

    [Theory]
    [InlineData("BTC", "USD", true)]
    [InlineData("BTC", "USDT", true)]
    [InlineData("USDC", "BTC", true)]
    [InlineData("BTC", "ETH", false)]
    [InlineData("ETH", "BTC", false)]
    [InlineData("BTC", "BTC", false)]
    [InlineData("ETH", "USD", false)]
    public void IsValueableBitcoinPair_OnlyAcceptsBitcoinAgainstFiatOrAStablecoin(
        string baseAsset,
        string quoteAsset,
        bool expected
    ) => Assert.Equal(expected, SharedCryptoExchangeApiClient.IsValueableBitcoinPair(baseAsset, quoteAsset));

    [Theory]
    [InlineData("USDT", 2)]
    [InlineData("USDC", 2)]
    [InlineData("EURC", 1)]
    [InlineData("EUR", 1)]
    [InlineData("CHF", 3)]
    public void TryGetFiatCurrency_MapsStablecoinsToTheirPeg(string asset, int expectedId)
    {
        Assert.True(SharedCryptoExchangeApiClient.TryGetFiatCurrency(asset, out var currency));
        Assert.Equal(expectedId, currency.Id);
    }

    [Fact]
    public void TryGetFiatCurrency_RejectsUnsupportedCrypto()
    {
        Assert.False(SharedCryptoExchangeApiClient.TryGetFiatCurrency("ETH", out _));
    }

    private static SharedSymbol Spot(string baseAsset, string quoteAsset) =>
        new(TradingMode.Spot, baseAsset, quoteAsset);

    private static SharedUserTrade Trade(
        SharedOrderSide? side,
        decimal quantity,
        decimal price
    ) =>
        new(
            Spot("BTC", "USD"),
            "BTC/USD",
            "order-1",
            Guid.NewGuid().ToString(),
            side,
            quantity,
            price,
            Timestamp
        );
}
