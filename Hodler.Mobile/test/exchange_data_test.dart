import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';

void main() {
  test('every exchange ships its official mark', () {
    for (final exchange in ExchangeData.getAllExchanges()) {
      expect(exchange.logoPath, startsWith('assets/images/exchanges/'));
      expect(
        File(exchange.logoPath).existsSync(),
        isTrue,
        reason: '${exchange.name} is missing ${exchange.logoPath}',
      );
    }
  });

  test('every exchange id except unknown has picker data', () {
    final ids = CryptoExchangeId.values.where(
      (id) => id != CryptoExchangeId.unknown,
    );

    expect(ExchangeData.exchanges.length, ids.length);
    expect(ExchangeData.getAllExchanges().length, ids.length);

    for (final id in ids) {
      final exchange = ExchangeData.getExchangeById(id);

      expect(exchange, isNotNull, reason: '$id has no picker entry');
      expect(exchange!.id, id);
      expect(exchange.name, id.value);
    }
  });

  test('picker order matches the numeric exchange id', () {
    final exchanges = ExchangeData.getAllExchanges();

    for (var index = 0; index < exchanges.length; index++) {
      final expectedId = CryptoExchangeId.values[index + 1];
      expect(exchanges[index].id, expectedId);
      expect(exchanges[index].id.index, index + 1);
    }
  });

  test('unknown maps to no picker entry', () {
    expect(ExchangeData.getExchangeById(CryptoExchangeId.unknown), isNull);
  });

  test('exchanges Hodler cannot import are resolvable but never offered', () {
    const withdrawn = {
      CryptoExchangeId.okx,
      CryptoExchangeId.bitMEX,
      CryptoExchangeId.coinEx,
    };

    for (final id in withdrawn) {
      final exchange = ExchangeData.getExchangeById(id);

      // The entry stays so a stored connection can still render its name.
      expect(exchange, isNotNull, reason: '$id lost its picker entry');
      expect(exchange!.isSupported, isFalse, reason: '$id must not be offered');
    }

    final selectable = ExchangeData.selectable;

    expect(selectable.length, ExchangeData.exchanges.length - withdrawn.length);
    expect(selectable.every((exchange) => exchange.isSupported), isTrue);
    expect(
      selectable.where((exchange) => withdrawn.contains(exchange.id)),
      isEmpty,
      reason: 'an unsupported exchange is still offered in the wizard',
    );
  });

  test('credential requirements match the backend catalog', () {
    expect(
      ExchangeData.getExchangeById(CryptoExchangeId.bitPanda)!.requiresSecret,
      isFalse,
    );

    for (final id in CryptoExchangeId.values.where(
      (id) => id != CryptoExchangeId.unknown && id != CryptoExchangeId.bitPanda,
    )) {
      expect(
        ExchangeData.getExchangeById(id)!.requiresSecret,
        isTrue,
        reason: '$id must ask for an API secret',
      );
    }

    const passphraseExchanges = {
      CryptoExchangeId.bitget,
      CryptoExchangeId.bitMart,
      CryptoExchangeId.deepCoin,
      CryptoExchangeId.kucoin,
      CryptoExchangeId.okx,
    };

    for (final id in CryptoExchangeId.values.where(
      (id) => id != CryptoExchangeId.unknown,
    )) {
      expect(
        ExchangeData.getExchangeById(id)!.requiresPassphrase,
        passphraseExchanges.contains(id),
        reason: '$id passphrase requirement does not match the backend',
      );
    }
  });

  test('display names match the backend descriptions', () {
    expect(CryptoExchangeId.cryptoCom.value, 'Crypto.com');
    expect(CryptoExchangeId.gateIo.value, 'Gate.io');
    expect(CryptoExchangeId.bitMEX.value, 'BitMEX');
    expect(CryptoExchangeId.xt.value, 'XT');
  });
}
