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
}
