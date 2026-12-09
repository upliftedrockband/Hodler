using System.ComponentModel;

namespace Hodler.Domain.CryptoExchanges.Models;

/// <summary>
/// Exchanges Hodler can import a Bitcoin trade history from.
/// </summary>
/// <remarks>
/// The numeric values are part of the public contract: the API serializes this
/// enum as a number and the Flutter client maps it back by index, while
/// <c>POST /api/Portfolio/sync/{exchangeName}</c> and
/// <c>DELETE /api/Portfolio/exchange/{exchangeName}</c> accept the number in the
/// route. Never renumber an existing member; append new exchanges at the end and
/// keep <c>Hodler.Mobile/lib/features/exchange/domain/crypto_exchange_names.dart</c>
/// in the same order.
/// </remarks>
public enum CryptoExchangeName
{
    [Description("Unknown")] Unknown = 0,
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
