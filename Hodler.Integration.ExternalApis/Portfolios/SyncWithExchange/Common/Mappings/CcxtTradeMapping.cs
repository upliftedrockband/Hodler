using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Common.Mappings;

/// <summary>
/// Mapster profile for mapping CCXT trade data to TransactionInfo domain model.
/// </summary>
public class CcxtTradeMapping : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        config.NewConfig<(Dictionary<string, object> trade, string symbol, CryptoExchangeName exchangeName), TransactionInfo?>()
            .MapWith(src => MapCcxtTradeToTransactionInfo(src.trade, src.symbol, src.exchangeName));
    }

    private static TransactionInfo? MapCcxtTradeToTransactionInfo(
        Dictionary<string, object> trade,
        string symbol,
        CryptoExchangeName exchangeName)
    {
        try
        {
            // Extract trade data from CCXT format
            var timestamp = ExtractTimestamp(trade);
            var side = ExtractSide(trade);
            var isBuy = side?.Equals("buy", StringComparison.OrdinalIgnoreCase) ?? false;

            var amount = ExtractDecimal(trade, "amount");
            var price = ExtractDecimal(trade, "price");
            var cost = ExtractCost(trade, amount, price);

            // Extract fee if available
            var transactionFee = ExtractTransactionFee(trade);

            // Determine fiat currency from symbol (e.g., "BTC/USDT" -> USDT)
            var quoteCurrency = symbol.Split('/').LastOrDefault() ?? "USD";
            var fiatCurrency = GetFiatCurrency(quoteCurrency);

            return new TransactionInfo(
                new TransactionId(Guid.NewGuid()),
                isBuy ? TransactionType.Buy : TransactionType.Sell,
                new FiatAmount(cost, fiatCurrency),
                new BitcoinAmount(amount),
                new FiatAmount(price, fiatCurrency),
                timestamp,
                TransactionSource.FromExchange(exchangeName),
                transactionFee
            );
        }
        catch
        {
            // Skip malformed trades
            return null;
        }
    }

    private static DateTimeOffset ExtractTimestamp(Dictionary<string, object> trade)
    {
        if (trade.ContainsKey("timestamp") && trade["timestamp"] != null)
        {
            return DateTimeOffset.FromUnixTimeMilliseconds(Convert.ToInt64(trade["timestamp"]));
        }
        return DateTimeOffset.UtcNow;
    }

    private static string? ExtractSide(Dictionary<string, object> trade)
    {
        return trade.ContainsKey("side") ? trade["side"]?.ToString() : null;
    }

    private static decimal ExtractDecimal(Dictionary<string, object> trade, string key)
    {
        return trade.ContainsKey(key) ? Convert.ToDecimal(trade[key]) : 0m;
    }

    private static decimal ExtractCost(Dictionary<string, object> trade, decimal amount, decimal price)
    {
        return trade.ContainsKey("cost") ? Convert.ToDecimal(trade["cost"]) : amount * price;
    }

    private static BitcoinAmount? ExtractTransactionFee(Dictionary<string, object> trade)
    {
        if (trade.ContainsKey("fee") && trade["fee"] is Dictionary<string, object> feeDict)
        {
            if (feeDict.ContainsKey("cost") && feeDict.ContainsKey("currency"))
            {
                var feeCurrency = feeDict["currency"]?.ToString();
                if (feeCurrency?.Equals("BTC", StringComparison.OrdinalIgnoreCase) ?? false)
                {
                    var feeCost = Convert.ToDecimal(feeDict["cost"]);
                    return new BitcoinAmount(feeCost);
                }
            }
        }
        return null;
    }

    private static FiatCurrency GetFiatCurrency(string currencyCode)
    {
        // Reuse the static mapping from base class
        return CcxtExchangeApiClientBase.CurrencyMappings.GetValueOrDefault(currencyCode, FiatCurrency.UsDollar);
    }
}
