import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/insights/domain/bitcoin_news.dart';

void main() {
  group('BitcoinNewsArticle.fromJson', () {
    test('reads a headline, its source and published date', () {
      final article = BitcoinNewsArticle.fromJson({
        'title': 'Bitcoin breaks a record',
        'url': 'https://cointelegraph.com/news/bitcoin-breaks-a-record',
        'source': 'Cointelegraph',
        'publishedAt': '2026-12-02T10:00:00+00:00',
        'summary': 'The price moved.',
      });

      expect(article, isNotNull);
      expect(article!.title, 'Bitcoin breaks a record');
      expect(article.source, 'Cointelegraph');
      expect(article.summary, 'The price moved.');
      expect(article.publishedAt, isNotNull);
    });

    test('drops a headline without a title or a link', () {
      expect(
        BitcoinNewsArticle.fromJson({
          'title': '',
          'url': 'https://example.com/story',
        }),
        isNull,
      );
      expect(
        BitcoinNewsArticle.fromJson({
          'title': 'Nothing to read',
          'url': '',
        }),
        isNull,
      );
    });

    test('reads an article without a date or summary', () {
      final article = BitcoinNewsArticle.fromJson({
        'title': 'A headline',
        'url': 'https://example.com/story',
        'source': 'Bitcoin Magazine',
        'summary': '   ',
      });

      expect(article, isNotNull);
      expect(article!.publishedAt, isNull);
      expect(article.summary, isNull);
    });
  });
}
