using System.ComponentModel;

namespace Hodler.Domain.CryptoExchanges.Models;

/// <summary>
/// The exchange an API credential belongs to.
/// </summary>
/// <remarks>
/// Values mirror <see cref="CryptoExchangeName"/> so a single numeric exchange
/// id identifies both the exchange and the credential it needs. The description
/// is persisted in the database, therefore never rename an existing member.
/// </remarks>
public enum ApiKeyName
{
    [Description("BitPanda")] BitPanda = 1,
    [Description("Kraken")] Kraken = 2,
    [Description("Binance")] Binance = 3,
    [Description("BingX")] BingX = 4,
    [Description("Bitfinex")] Bitfinex = 5,
    [Description("Bitget")] Bitget = 6,
    [Description("BitMart")] BitMart = 7,
    [Description("BitMEX")] BitMEX = 8,
    [Description("Bybit")] Bybit = 9,
    [Description("Coinbase")] Coinbase = 10,
    [Description("CoinEx")] CoinEx = 11,
    [Description("CoinW")] CoinW = 12,
    [Description("Crypto.com")] CryptoCom = 13,
    [Description("DeepCoin")] DeepCoin = 14,
    [Description("Gate.io")] GateIo = 15,
    [Description("HTX")] HTX = 16,
    [Description("HyperLiquid")] HyperLiquid = 17,
    [Description("Kucoin")] Kucoin = 18,
    [Description("Mexc")] Mexc = 19,
    [Description("OKX")] OKX = 20,
    [Description("Toobit")] Toobit = 21,
    [Description("WhiteBit")] WhiteBit = 22,
    [Description("XT")] XT = 23
}
