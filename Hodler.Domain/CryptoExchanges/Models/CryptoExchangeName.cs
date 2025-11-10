using System.ComponentModel;

namespace Hodler.Domain.CryptoExchanges.Models;

public enum CryptoExchangeName
{
    [Description("Unknown")] Unknown = 0,
    [Description("BitPanda")] BitPanda = 1,
    [Description("Kraken")] Kraken = 2,
    [Description("Binance")] Binance = 3,
    [Description("Coinbase")] Coinbase = 4,
    [Description("Bybit")] Bybit = 5,
    [Description("OKX")] OKX = 6,
    [Description("Bitfinex")] Bitfinex = 7,
    [Description("KuCoin")] KuCoin = 8,
    [Description("Gate.io")] GateIo = 9,
    [Description("HTX")] HTX = 10,
    [Description("Bitget")] Bitget = 11,
    [Description("MEXC")] MEXC = 12,
    [Description("Crypto.com")] CryptoCom = 13,
    [Description("BingX")] BingX = 14,
    [Description("BitMart")] BitMart = 15,
    [Description("WhiteBit")] WhiteBit = 16,
    [Description("CoinEx")] CoinEx = 17,
    [Description("Upbit")] Upbit = 18
}