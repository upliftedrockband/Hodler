import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/insights/domain/market_sentiment.dart';

void main() {
  group('MarketSentiment.fromJson', () {
    test('reads the score, band and timestamps', () {
      final sentiment = MarketSentiment.fromJson({
        'value': 72,
        'band': 3,
        'updatedAt': '2026-12-02T00:00:00+00:00',
      });

      expect(sentiment.value, 72);
      expect(sentiment.band, MarketSentimentBand.greed);
      expect(sentiment.updatedAt, isNotNull);
      expect(sentiment.value, isNotNull);
    });

    test('derives the band when the payload omits it', () {
      expect(
        MarketSentiment.fromJson({'value': 12}).band,
        MarketSentimentBand.extremeFear,
      );
      expect(
        MarketSentiment.fromJson({'value': 90}).band,
        MarketSentimentBand.extremeGreed,
      );
    });

    test('reads a score the API sent as a string', () {
      final sentiment = MarketSentiment.fromJson({'value': '64'});

      expect(sentiment.value, 64);
      expect(sentiment.band, MarketSentimentBand.greed);
    });

    test('falls back to neutral for a band the client does not know', () {
      final sentiment = MarketSentiment.fromJson({'value': 60, 'band': 99});

      expect(sentiment.band, MarketSentimentBand.neutral);
    });

    test('is unavailable when the payload carries no usable score', () {
      expect(MarketSentiment.fromJson({}).value, isNull);
      expect(MarketSentiment.fromJson({'value': 'unavailable'}).value, isNull);
      expect(const MarketSentiment.empty().value, isNull);
    });
  });

  group('MarketSentimentBand', () {
    test('splits the scale where the server does', () {
      expect(MarketSentimentBand.forScore(24), MarketSentimentBand.extremeFear);
      expect(MarketSentimentBand.forScore(25), MarketSentimentBand.fear);
      expect(MarketSentimentBand.forScore(55), MarketSentimentBand.neutral);
      expect(MarketSentimentBand.forScore(56), MarketSentimentBand.greed);
      expect(MarketSentimentBand.forScore(76), MarketSentimentBand.extremeGreed);
    });

    test('names the direction of each side', () {
      expect(MarketSentimentBand.extremeFear.isFear, isTrue);
      expect(MarketSentimentBand.fear.isFear, isTrue);
      expect(MarketSentimentBand.neutral.isFear, isFalse);
      expect(MarketSentimentBand.neutral.isGreed, isFalse);
      expect(MarketSentimentBand.greed.isGreed, isTrue);
      expect(MarketSentimentBand.extremeGreed.isGreed, isTrue);
    });
  });
}
