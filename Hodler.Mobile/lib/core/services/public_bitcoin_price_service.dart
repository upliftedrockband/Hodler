import 'package:dio/dio.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/dependency_injection.dart';

/// Prices surfaces that have no session, such as the public landing page.
///
/// The API's `/api/Market/bitcoinPrice` route is anonymous for exactly this
/// case: it reports the same ticker reading a portfolio summary would carry, so
/// the donation dialog can turn a fiat preset into a `bitcoin:` amount without
/// the user being signed in. Every failure returns null; the caller then keeps
/// the manual amount field instead of inventing a price.
class PublicBitcoinPriceService {
  PublicBitcoinPriceService(this._dio);

  final Dio _dio;

  static const String pricePath = '/api/Market/bitcoinPrice';

  Future<double?> currentPrice(FiatCurrency currency) async {
    try {
      final response = await _dio
          .get(pricePath, queryParameters: {'currency': currency.value})
          .timeout(const Duration(seconds: 4));
      final data = response.data;
      if (data is! Map) return null;

      final amount = (data['amount'] as num?)?.toDouble();
      return amount != null && amount > 0 ? amount : null;
    } catch (_) {
      return null;
    }
  }
}

/// Loads [currency]'s price through the app container.
///
/// Trees built without dependency injection (widget tests, previews) simply get
/// null, which reads the same as an unreachable instance: no fiat presets.
Future<double?> loadPublicBitcoinPrice(FiatCurrency currency) async {
  if (!getIt.isRegistered<PublicBitcoinPriceService>()) return null;
  return getIt<PublicBitcoinPriceService>().currentPrice(currency);
}
