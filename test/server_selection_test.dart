import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';

class _FakeServerStorage implements ServerStorageService {
  String? uri;
  int reads = 0;
  int writes = 0;
  int clears = 0;

  _FakeServerStorage({this.uri});

  @override
  Future<String?> getServerUri() async {
    reads++;
    return uri;
  }

  @override
  Future<void> setServerUri(String uri) async {
    writes++;
    this.uri = uri;
  }

  @override
  Future<void> clearServerUri() async {
    clears++;
    uri = null;
  }
}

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

  group('ServerBloc embedded server', () {
    const embeddedUri = 'https://hodler.example.com';

    ServerBloc createBloc(
      _FakeServerStorage storage, {
      String? Function()? embeddedServerUri,
      Dio? dio,
    }) {
      return ServerBloc(
        storage,
        dio ?? Dio(),
        embeddedServerUri: embeddedServerUri,
      );
    }

    test('loads the current origin without touching storage', () async {
      final storage = _FakeServerStorage();
      final dio = Dio();
      final bloc = createBloc(
        storage,
        embeddedServerUri: () => embeddedUri,
        dio: dio,
      );

      expect(bloc.isEmbedded, isTrue);

      final states = expectLater(
        bloc.stream,
        emitsInOrder([isA<ServerLoading>(), isA<ServerConfigured>()]),
      );
      bloc.add(const LoadServerUri());
      await states;

      expect(bloc.state, isA<ServerConfigured>());
      expect((bloc.state as ServerConfigured).uri, embeddedUri);
      expect(dio.options.baseUrl, embeddedUri);
      expect(storage.reads, 0);
    });

    test(
      'ignores clearing the server so the selection page cannot return',
      () async {
        final storage = _FakeServerStorage(uri: 'https://other.example.com');
        final bloc = createBloc(storage, embeddedServerUri: () => embeddedUri);

        final states = expectLater(bloc.stream, emits(isA<ServerConfigured>()));
        bloc.add(const ClearServerUri());
        await states;

        expect((bloc.state as ServerConfigured).uri, embeddedUri);
        expect(storage.clears, 0);
      },
    );

    test('ignores saving a different server', () async {
      final storage = _FakeServerStorage();
      final bloc = createBloc(storage, embeddedServerUri: () => embeddedUri);

      final states = expectLater(
        bloc.stream,
        emitsInOrder([isA<ServerLoading>(), isA<ServerConfigured>()]),
      );
      bloc.add(const SaveServerUri('https://other.example.com'));
      await states;

      expect((bloc.state as ServerConfigured).uri, embeddedUri);
      expect(storage.writes, 0);
    });

    test('keeps the normal flow when there is no embedded marker', () async {
      final storage = _FakeServerStorage(uri: 'https://example.com/');
      final bloc = createBloc(storage);

      expect(bloc.isEmbedded, isFalse);

      final states = expectLater(
        bloc.stream,
        emitsInOrder([isA<ServerLoading>(), isA<ServerConfigured>()]),
      );
      bloc.add(const LoadServerUri());
      await states;

      expect((bloc.state as ServerConfigured).uri, 'https://example.com');
      expect(storage.reads, 1);
    });
  });
}
