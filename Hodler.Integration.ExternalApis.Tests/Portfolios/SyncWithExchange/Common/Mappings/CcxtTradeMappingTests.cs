using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common.Mappings;
using Mapster;

namespace Hodler.Integration.ExternalApis.Tests.Portfolios.SyncWithExchange.Common.Mappings;

public class CcxtTradeMappingTests
{
    private readonly TypeAdapterConfig _config;

    public CcxtTradeMappingTests()
    {
        _config = new TypeAdapterConfig();
        new CcxtTradeMapping().Register(_config);
    }

    [Fact]
    public void MapCcxtTrade_WithValidBuyTrade_ReturnsCorrectTransactionInfo()
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L, // Unix timestamp in milliseconds
            ["side"] = "buy",
            ["amount"] = 0.5m,
            ["price"] = 50000m,
            ["cost"] = 25000m
        };
        var symbol = "BTC/USDT";
        var exchangeName = CryptoExchangeName.Binance;

        // Act
        var result = (trade, symbol, exchangeName).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(TransactionType.Buy, result.Type);
        Assert.Equal(0.5m, result.BtcAmount.Amount);
        Assert.Equal(50000m, result.MarketPrice.Amount);
        Assert.Equal(25000m, result.FiatAmount.Amount);
        Assert.Equal(FiatCurrency.UsDollar, result.FiatAmount.FiatCurrency);
        Assert.True(result.TransactionSource.Is(exchangeName));
    }

    [Fact]
    public void MapCcxtTrade_WithValidSellTrade_ReturnsCorrectTransactionInfo()
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L,
            ["side"] = "sell",
            ["amount"] = 0.25m,
            ["price"] = 48000m,
            ["cost"] = 12000m
        };
        var symbol = "BTC/EUR";
        var exchangeName = CryptoExchangeName.Kraken;

        // Act
        var result = (trade, symbol, exchangeName).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(TransactionType.Sell, result.Type);
        Assert.Equal(0.25m, result.BtcAmount.Amount);
        Assert.Equal(48000m, result.MarketPrice.Amount);
        Assert.Equal(FiatCurrency.Euro, result.FiatAmount.FiatCurrency);
    }

    [Fact]
    public void MapCcxtTrade_WithBTCFee_IncludesTransactionFee()
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L,
            ["side"] = "buy",
            ["amount"] = 1.0m,
            ["price"] = 50000m,
            ["cost"] = 50000m,
            ["fee"] = new Dictionary<string, object>
            {
                ["cost"] = 0.001m,
                ["currency"] = "BTC"
            }
        };
        var symbol = "BTC/USDT";
        var exchangeName = CryptoExchangeName.Coinbase;

        // Act
        var result = (trade, symbol, exchangeName).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(result);
        Assert.NotNull(result.TransactionFee);
        Assert.Equal(0.001m, result.TransactionFee.Amount);
    }

    [Fact]
    public void MapCcxtTrade_WithNonBTCFee_DoesNotIncludeTransactionFee()
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L,
            ["side"] = "buy",
            ["amount"] = 1.0m,
            ["price"] = 50000m,
            ["cost"] = 50000m,
            ["fee"] = new Dictionary<string, object>
            {
                ["cost"] = 10m,
                ["currency"] = "USDT"
            }
        };
        var symbol = "BTC/USDT";
        var exchangeName = CryptoExchangeName.Binance;

        // Act
        var result = (trade, symbol, exchangeName).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(result);
        Assert.Null(result.TransactionFee);
    }

    [Fact]
    public void MapCcxtTrade_WithMissingCost_CalculatesFromAmountAndPrice()
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L,
            ["side"] = "buy",
            ["amount"] = 0.5m,
            ["price"] = 50000m
            // cost is missing
        };
        var symbol = "BTC/USD";
        var exchangeName = CryptoExchangeName.Coinbase;

        // Act
        var result = (trade, symbol, exchangeName).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(25000m, result.FiatAmount.Amount); // 0.5 * 50000
    }

    [Fact]
    public void MapCcxtTrade_WithDifferentCurrencies_MapsCorrectly()
    {
        // Arrange - Test GBP
        var tradeGBP = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L,
            ["side"] = "buy",
            ["amount"] = 1.0m,
            ["price"] = 40000m,
            ["cost"] = 40000m
        };

        // Act
        var resultGBP = (tradeGBP, "BTC/GBP", CryptoExchangeName.Kraken).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(resultGBP);
        Assert.Equal(FiatCurrency.BritishPound, resultGBP.FiatAmount.FiatCurrency);
    }

    [Fact]
    public void MapCcxtTrade_WithMissingTimestamp_UsesCurrentTime()
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["side"] = "buy",
            ["amount"] = 1.0m,
            ["price"] = 50000m,
            ["cost"] = 50000m
            // timestamp is missing
        };
        var beforeTest = DateTimeOffset.UtcNow;

        // Act
        var result = (trade, "BTC/USDT", CryptoExchangeName.Binance).Adapt<TransactionInfo?>(_config);
        var afterTest = DateTimeOffset.UtcNow;

        // Assert
        Assert.NotNull(result);
        Assert.True(result.Timestamp >= beforeTest && result.Timestamp <= afterTest);
    }

    [Fact]
    public void MapCcxtTrade_WithMalformedData_ReturnsNull()
    {
        // Arrange - Missing critical fields
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = "invalid"  // This will cause parsing to fail
        };

        // Act
        var result = (trade, "BTC/USDT", CryptoExchangeName.Binance).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.Null(result);
    }

    [Theory]
    [InlineData("USDT")]
    [InlineData("USD")]
    [InlineData("USDC")]
    [InlineData("BUSD")]
    public void MapCcxtTrade_WithUSDVariants_MapsToUsDollar(string currency)
    {
        // Arrange
        var trade = new Dictionary<string, object>
        {
            ["timestamp"] = 1699876543000L,
            ["side"] = "buy",
            ["amount"] = 1.0m,
            ["price"] = 50000m,
            ["cost"] = 50000m
        };
        var symbol = $"BTC/{currency}";

        // Act
        var result = (trade, symbol, CryptoExchangeName.Binance).Adapt<TransactionInfo?>(_config);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(FiatCurrency.UsDollar, result.FiatAmount.FiatCurrency);
    }
}
