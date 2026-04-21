import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';

void main() {
  group('ServerBloc.validateUri', () {
    test('returns error for empty string', () {
      expect(ServerBloc.validateUri(''), isNotNull);
      expect(ServerBloc.validateUri('   '), isNotNull);
    });

    test('returns error for null', () {
      expect(ServerBloc.validateUri(null), isNotNull);
    });

    test('returns error for missing scheme', () {
      expect(ServerBloc.validateUri('example.com'), isNotNull);
    });

    test('returns error for ftp scheme', () {
      expect(ServerBloc.validateUri('ftp://example.com'), isNotNull);
    });

    test('returns error for httpx scheme (not accepted)', () {
      expect(ServerBloc.validateUri('httpx://example.com'), isNotNull);
    });

    test('returns null for valid http URL', () {
      expect(ServerBloc.validateUri('http://example.com'), isNull);
    });

    test('returns null for valid https URL', () {
      expect(ServerBloc.validateUri('https://example.com'), isNull);
    });

    test('returns null for IP address with port', () {
      expect(ServerBloc.validateUri('http://192.168.1.10:8080'), isNull);
    });

    test('returns null for https URL with path', () {
      expect(ServerBloc.validateUri('https://example.com/api'), isNull);
    });

    test('returns null for localhost with port', () {
      expect(ServerBloc.validateUri('http://localhost:5469'), isNull);
    });
  });

  group('ServerBloc.checkUri', () {
    test('returns ServerUriError.empty for null or blank', () {
      expect(ServerBloc.checkUri(null), ServerUriError.empty);
      expect(ServerBloc.checkUri(''), ServerUriError.empty);
      expect(ServerBloc.checkUri('  '), ServerUriError.empty);
    });

    test('returns ServerUriError.invalidFormat for non-http schemes', () {
      expect(ServerBloc.checkUri('ftp://example.com'),
          ServerUriError.invalidFormat);
      expect(ServerBloc.checkUri('httpx://example.com'),
          ServerUriError.invalidFormat);
      expect(ServerBloc.checkUri('example.com'), ServerUriError.invalidFormat);
    });

    test('returns null for valid URIs', () {
      expect(ServerBloc.checkUri('http://example.com'), isNull);
      expect(ServerBloc.checkUri('https://example.com'), isNull);
      expect(ServerBloc.checkUri('http://192.168.1.1:8080'), isNull);
    });
  });

  group('ServerBloc.buildHubUrl', () {
    test('appends hub path correctly', () {
      expect(
        ServerBloc.buildHubUrl('https://example.com', 'priceCatalogHub'),
        'https://example.com/priceCatalogHub',
      );
    });

    test('does not produce double slash when base has no trailing slash', () {
      final url = ServerBloc.buildHubUrl('https://example.com', 'hub');
      // The URL contains '//' only as part of the scheme (https://),
      // not as a doubled path separator.
      expect(url, 'https://example.com/hub');
      expect(url.replaceFirst('://', ''), isNot(contains('//')));
    });

    test('works with IP address and port', () {
      expect(
        ServerBloc.buildHubUrl('http://192.168.1.1:8080', 'priceCatalogHub'),
        'http://192.168.1.1:8080/priceCatalogHub',
      );
    });
  });
}
