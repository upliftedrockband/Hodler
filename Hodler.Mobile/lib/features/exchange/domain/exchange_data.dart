import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';

class ExchangeData {
  static const exchanges = {
    1: ExchangeInfo(
      id: CryptoExchangeId.bitPanda,
      name: 'BitPanda',
      logoPath: 'assets/images/exchanges/bitpanda.png',
      requiresSecret: false,
    ),
    2: ExchangeInfo(
      id: CryptoExchangeId.kraken,
      name: 'Kraken',
      logoPath: 'assets/images/exchanges/kraken.png',
      requiresSecret: true,
    ),
    3: ExchangeInfo(
      id: CryptoExchangeId.binance,
      name: 'Binance',
      logoPath: 'assets/images/exchanges/binance.png',
      requiresSecret: true,
    ),
    4: ExchangeInfo(
      id: CryptoExchangeId.bingX,
      name: 'BingX',
      logoPath: 'assets/images/exchanges/bingx.png',
      requiresSecret: true,
    ),
    5: ExchangeInfo(
      id: CryptoExchangeId.bitfinex,
      name: 'Bitfinex',
      logoPath: 'assets/images/exchanges/bitfinex.png',
      requiresSecret: true,
    ),
    6: ExchangeInfo(
      id: CryptoExchangeId.bitget,
      name: 'Bitget',
      logoPath: 'assets/images/exchanges/bitget.png',
      requiresSecret: true,
      requiresPassphrase: true,
    ),
    7: ExchangeInfo(
      id: CryptoExchangeId.bitMart,
      name: 'BitMart',
      logoPath: 'assets/images/exchanges/bitmart.png',
      requiresSecret: true,
      requiresPassphrase: true,
    ),
    8: ExchangeInfo(
      id: CryptoExchangeId.bitMEX,
      name: 'BitMEX',
      logoPath: 'assets/images/exchanges/bitmex.png',
      requiresSecret: true,
      isSupported: false,
    ),
    9: ExchangeInfo(
      id: CryptoExchangeId.bybit,
      name: 'Bybit',
      logoPath: 'assets/images/exchanges/bybit.png',
      requiresSecret: true,
    ),
    10: ExchangeInfo(
      id: CryptoExchangeId.coinbase,
      name: 'Coinbase',
      logoPath: 'assets/images/exchanges/coinbase.png',
      requiresSecret: true,
    ),
    11: ExchangeInfo(
      id: CryptoExchangeId.coinEx,
      name: 'CoinEx',
      logoPath: 'assets/images/exchanges/coinex.png',
      requiresSecret: true,
      isSupported: false,
    ),
    12: ExchangeInfo(
      id: CryptoExchangeId.coinW,
      name: 'CoinW',
      logoPath: 'assets/images/exchanges/coinw.png',
      requiresSecret: true,
    ),
    13: ExchangeInfo(
      id: CryptoExchangeId.cryptoCom,
      name: 'Crypto.com',
      logoPath: 'assets/images/exchanges/cryptocom.png',
      requiresSecret: true,
    ),
    14: ExchangeInfo(
      id: CryptoExchangeId.deepCoin,
      name: 'DeepCoin',
      logoPath: 'assets/images/exchanges/deepcoin.png',
      requiresSecret: true,
      requiresPassphrase: true,
    ),
    15: ExchangeInfo(
      id: CryptoExchangeId.gateIo,
      name: 'Gate.io',
      logoPath: 'assets/images/exchanges/gateio.png',
      requiresSecret: true,
    ),
    16: ExchangeInfo(
      id: CryptoExchangeId.htx,
      name: 'HTX',
      logoPath: 'assets/images/exchanges/htx.png',
      requiresSecret: true,
    ),
    17: ExchangeInfo(
      id: CryptoExchangeId.hyperLiquid,
      name: 'HyperLiquid',
      logoPath: 'assets/images/exchanges/hyperliquid.png',
      requiresSecret: true,
    ),
    18: ExchangeInfo(
      id: CryptoExchangeId.kucoin,
      name: 'Kucoin',
      logoPath: 'assets/images/exchanges/kucoin.png',
      requiresSecret: true,
      requiresPassphrase: true,
    ),
    19: ExchangeInfo(
      id: CryptoExchangeId.mexc,
      name: 'Mexc',
      logoPath: 'assets/images/exchanges/mexc.png',
      requiresSecret: true,
    ),
    20: ExchangeInfo(
      id: CryptoExchangeId.okx,
      name: 'OKX',
      logoPath: 'assets/images/exchanges/okx.png',
      requiresSecret: true,
      requiresPassphrase: true,
      isSupported: false,
    ),
    21: ExchangeInfo(
      id: CryptoExchangeId.toobit,
      name: 'Toobit',
      logoPath: 'assets/images/exchanges/toobit.png',
      requiresSecret: true,
    ),
    22: ExchangeInfo(
      id: CryptoExchangeId.whiteBit,
      name: 'WhiteBit',
      logoPath: 'assets/images/exchanges/whitebit.png',
      requiresSecret: true,
    ),
    23: ExchangeInfo(
      id: CryptoExchangeId.xt,
      name: 'XT',
      logoPath: 'assets/images/exchanges/xt.png',
      requiresSecret: true,
    ),
  };

  static ExchangeInfo? getExchangeById(CryptoExchangeId id) =>
      exchanges[id.index];
  static List<ExchangeInfo> getAllExchanges() => exchanges.values.toList();

  /// Exchanges offered in the connect wizard.
  ///
  /// The unsupported exchanges stay in [exchanges] because a connection stored
  /// before they were withdrawn must still render and be removable, but their
  /// trade history cannot be imported, so they are never offered. This mirrors
  /// `WalletType.selectable`.
  static List<ExchangeInfo> get selectable =>
      exchanges.values.where((exchange) => exchange.isSupported).toList();
}

class ExchangeInfo {
  final CryptoExchangeId id;
  final String name;

  /// The exchange's official square brand mark, bundled under
  /// `assets/images/exchanges/` and painted edge to edge on a white plate, so
  /// the picker, the landing rail and the card all show the real icon.
  final String logoPath;
  final bool requiresSecret;

  /// Whether the exchange needs a passphrase or memo as a third credential.
  final bool requiresPassphrase;

  /// Whether Hodler can import this exchange's trade history. Kept in sync with
  /// the backend catalog; unsupported entries are listed but not offered.
  final bool isSupported;

  const ExchangeInfo({
    required this.id,
    required this.name,
    required this.logoPath,
    required this.requiresSecret,
    this.requiresPassphrase = false,
    this.isSupported = true,
  });
}
