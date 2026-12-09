/// Exchanges Hodler can connect to.
///
/// The order and therefore the [index] of each value must match the numeric
/// value of the backend `CryptoExchangeName` enum: the API serializes the
/// exchange as a number and this enum maps it back by index. Never reorder or
/// remove a value; append new exchanges at the end.
enum CryptoExchangeId {
  unknown,
  bitPanda,
  kraken,
  binance,
  bingX,
  bitfinex,
  bitget,
  bitMart,
  bitMEX,
  bybit,
  coinbase,
  coinEx,
  coinW,
  cryptoCom,
  deepCoin,
  gateIo,
  htx,
  hyperLiquid,
  kucoin,
  mexc,
  okx,
  toobit,
  whiteBit,
  xt,
}

extension CryptoExchangeNamesExtension on CryptoExchangeId {
  String get value {
    switch (this) {
      case CryptoExchangeId.bitPanda:
        return 'BitPanda';
      case CryptoExchangeId.kraken:
        return 'Kraken';
      case CryptoExchangeId.binance:
        return 'Binance';
      case CryptoExchangeId.bingX:
        return 'BingX';
      case CryptoExchangeId.bitfinex:
        return 'Bitfinex';
      case CryptoExchangeId.bitget:
        return 'Bitget';
      case CryptoExchangeId.bitMart:
        return 'BitMart';
      case CryptoExchangeId.bitMEX:
        return 'BitMEX';
      case CryptoExchangeId.bybit:
        return 'Bybit';
      case CryptoExchangeId.coinbase:
        return 'Coinbase';
      case CryptoExchangeId.coinEx:
        return 'CoinEx';
      case CryptoExchangeId.coinW:
        return 'CoinW';
      case CryptoExchangeId.cryptoCom:
        return 'Crypto.com';
      case CryptoExchangeId.deepCoin:
        return 'DeepCoin';
      case CryptoExchangeId.gateIo:
        return 'Gate.io';
      case CryptoExchangeId.htx:
        return 'HTX';
      case CryptoExchangeId.hyperLiquid:
        return 'HyperLiquid';
      case CryptoExchangeId.kucoin:
        return 'Kucoin';
      case CryptoExchangeId.mexc:
        return 'Mexc';
      case CryptoExchangeId.okx:
        return 'OKX';
      case CryptoExchangeId.toobit:
        return 'Toobit';
      case CryptoExchangeId.whiteBit:
        return 'WhiteBit';
      case CryptoExchangeId.xt:
        return 'XT';
      case CryptoExchangeId.unknown:
        return 'Unknown';
    }
  }
}
