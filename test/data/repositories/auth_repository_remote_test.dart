import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interview_loop/data/repositories/auth/auth_repository_remote.dart';
import 'package:interview_loop/data/repositories/auth/session_manager.dart';
import 'package:interview_loop/data/services/api/api_client.dart';
import 'package:interview_loop/data/services/api/auth_api_client.dart';
import 'package:interview_loop/data/services/auth/token_storage.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/auth.dart';
import 'package:interview_loop/utils/result.dart';

typedef _Handler = FutureOr<http.Response> Function(http.Request request);

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

http.Response _pair(int n, [int status = 200]) => _json({
  'accessToken': 'access-$n',
  'refreshToken': 'refresh-$n',
  'expiresIn': 1800,
}, status);

http.Response _problem(int status, [Map<String, String>? errors]) =>
    _json({'title': 't', 'status': status, 'errors': ?errors}, status);

class _MemoryTokenStorage implements TokenStorage {
  StoredSession? session;
  bool fails = false;
  Exception? readError;
  int reads = 0;
  Completer<void>? readGate;
  Completer<void>? writeGate;

  @override
  Future<StoredSession?> read() async {
    reads++;
    await readGate?.future;
    if (readError case final error?) throw error;
    if (fails) throw Exception('storage');
    return session;
  }

  @override
  Future<void> write(StoredSession session) async {
    await writeGate?.future;
    if (fails) throw Exception('storage');
    this.session = session;
  }

  @override
  Future<void> clear() async {
    if (fails) throw Exception('storage');
    session = null;
  }
}

/// A server that accepts only [validAccess] on normal endpoints and rotates
/// single-use refresh tokens. [handlers] overrides a path.
class _Server {
  String validAccess = 'access-1';
  String validRefresh = 'refresh-1';
  int _issued = 1;
  final handlers = <String, _Handler>{};
  final requests = <http.Request>[];

  Iterable<http.Request> to(String path) =>
      requests.where((r) => r.url.path == path);

  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    await Future<void>.delayed(Duration.zero);
    final path = request.url.path;
    if (handlers[path] case final handler?) return handler(request);
    if (path == '/auth/refresh') return refresh(request);
    if (path == '/auth/logout') return http.Response('', 204);
    if (request.headers['authorization'] != 'Bearer $validAccess') {
      return _problem(401);
    }
    if (path == '/me') {
      return request.method == 'DELETE'
          ? http.Response('', 204)
          : _json({'id': 7, 'email': 'user@example.com'});
    }
    return _json(const <Object>[]);
  }

  http.Response refresh(http.Request request) {
    if (_refreshTokenOf(request) != validRefresh) return _problem(401);
    _issued++;
    validAccess = 'access-$_issued';
    validRefresh = 'refresh-$_issued';
    return _pair(_issued);
  }
}

String? _refreshTokenOf(http.Request request) =>
    (jsonDecode(request.body) as Map<String, dynamic>)['refreshToken']
        as String?;

Exception _errorOf(Result<Object?> result) => (result as Error).error;

void main() {
  late _Server server;
  late _MemoryTokenStorage storage;
  late ApiClient api;
  late AuthRepositoryRemote auth;

  const storageErrorState = AuthState.signedOut(SignOutReason.storageError);
  const expiredState = AuthState.signedOut(SignOutReason.sessionExpired);
  const loggedOutState = AuthState.signedOut(SignOutReason.none);
  late List<AuthState> changes;

  void start({StoredSession? stored, _Handler? transport}) {
    server = _Server();
    storage = _MemoryTokenStorage()..session = stored;
    final client = MockClient(
      (request) async => transport == null
          ? await server.handle(request)
          : await transport(request),
    );
    const baseUrl = 'http://10.0.2.2:8080';
    final authApi = AuthApiClient(baseUrl: baseUrl, httpClient: client);
    final session = SessionManager(
      authApiClient: authApi,
      tokenStorage: storage,
    );
    api = ApiClient(
      baseUrl: baseUrl,
      httpClient: client,
      accessTokens: session,
    );
    auth = AuthRepositoryRemote(
      authApiClient: authApi,
      apiClient: api,
      sessionManager: session,
    );
    changes = [];
    auth.state.addListener(() => changes.add(auth.state.value));
  }

  const stored = StoredSession(
    tokens: AuthTokens(accessToken: 'access-1', refreshToken: 'refresh-1'),
    email: 'user@example.com',
  );

  /// The access token has expired; the refresh token still works.
  void startExpired() {
    start(stored: stored);
    server.validAccess = 'other';
  }

  group('without a session', () {
    test('requests carry no Authorization header', () async {
      start();
      server.handlers['/categories'] = (_) => _json(const <Object>[]);

      expect(await api.getCategories(), isA<Ok<Object?>>());

      final headers = server.requests.single.headers;
      expect(headers.keys.map((k) => k.toLowerCase()), [
        'accept',
        'content-type',
      ]);
      expect(auth.state.value.status, AuthStatus.signedOut);
    });

    test('a 401 is returned without a refresh or retry', () async {
      start();

      final result = await api.getCategories();

      expect(_errorOf(result), isA<UnauthorizedException>());
      expect(server.requests, hasLength(1));
      expect(auth.state.value.status, AuthStatus.signedOut);
    });

    test('unreadable storage does not block requests', () async {
      start();
      storage.fails = true;
      server.handlers['/categories'] = (_) => _json(const <Object>[]);

      expect(await api.getCategories(), isA<Ok<Object?>>());
      expect(await auth.restore(), storageErrorState);
    });
  });

  group('restore', () {
    test('goes from unknown to signedIn; storage is read once', () async {
      start(stored: stored);
      expect(auth.state.value.status, AuthStatus.unknown);

      await Future.wait([
        auth.restore(),
        api.getCategories(),
        api.getCategories(),
      ]);

      expect(auth.state.value.status, AuthStatus.signedIn);
      expect(storage.reads, 1);
      for (final request in server.requests) {
        expect(request.headers['authorization'], 'Bearer access-1');
      }
    });

    test('unreadable storage: storageError, and the data is deleted', () async {
      start(stored: stored);
      storage.readError = const FormatException('broken');

      expect(await auth.restore(), storageErrorState);

      expect(changes, [storageErrorState]);
      expect(storage.session, isNull);
      expect(auth.savedEmail, isNull);
    });

    test('only an email left from an expired session: signed out', () async {
      start(stored: const StoredSession(email: 'user@example.com'));

      expect(await auth.restore(), loggedOutState);
      expect(auth.savedEmail, 'user@example.com');
    });

    test('a slow read does not replace a session that just started', () async {
      start(stored: stored);
      storage.readGate = Completer();
      server.handlers['/auth/login'] = (_) => _pair(9);

      final restored = auth.restore();
      await auth.login(email: 'a@b.co', password: 'password');
      storage.readGate!.complete();

      expect(await restored, const AuthState.signedIn());
      server.validAccess = 'access-9';
      expect(await api.getCategories(), isA<Ok<Object?>>());
    });
  });

  group('login and signUp', () {
    test('login stores the pair and signs in, without a Bearer header even '
        'when a session exists', () async {
      start(stored: stored);
      await auth.restore();
      server.handlers['/auth/login'] = (_) => _pair(5);

      final result = await auth.login(
        email: ' user@example.com ',
        password: ' pass word ',
      );

      expect(result, isA<Ok<void>>());
      final request = server.requests.single;
      expect(request.method, 'POST');
      expect(request.headers.containsKey('authorization'), isFalse);
      expect(jsonDecode(request.body), {
        'email': 'user@example.com',
        'password': ' pass word ',
      });
      expect(auth.state.value.status, AuthStatus.signedIn);
      expect(storage.session!.tokens!.accessToken, 'access-5');
      expect(storage.session!.tokens!.refreshToken, 'refresh-5');
      expect(auth.savedEmail, 'user@example.com');
      expect(storage.session!.email, 'user@example.com');
    });

    test('a 401 from login is wrong credentials: no refresh, and the state '
        'does not change', () async {
      start();
      await auth.restore();
      server.handlers['/auth/login'] = (_) => _problem(401);

      final result = await auth.login(email: 'a@b.co', password: 'wrong');

      expect(_errorOf(result), isA<UnauthorizedException>());
      expect(server.requests, hasLength(1));
      expect(auth.state.value.status, AuthStatus.signedOut);
    });

    test('signUp: 201 signs in; 400 has field errors; 409 conflict', () async {
      start();
      server.handlers['/auth/signup'] = (_) => _pair(1, 201);
      expect(
        await auth.signUp(email: 'a@b.co', password: 'password'),
        isA<Ok<void>>(),
      );
      expect(auth.state.value, const AuthState.signedIn(newAccount: true));

      start();
      await auth.restore();
      server.handlers['/auth/signup'] = (_) =>
          _problem(400, {'password': '8자 이상'});
      final invalid = await auth.signUp(email: 'a@b.co', password: 'x');
      expect((_errorOf(invalid) as ValidationException).fieldErrors, {
        'password': '8자 이상',
      });

      server.handlers['/auth/signup'] = (_) => _problem(409);
      final used = await auth.signUp(email: 'a@b.co', password: 'password');
      expect(_errorOf(used), isA<ConflictException>());
      expect(auth.state.value.status, AuthStatus.signedOut);
    });

    test('a storage failure keeps the session in memory', () async {
      start();
      storage.fails = true;
      server.handlers['/auth/login'] = (_) => _pair(1);

      await auth.login(email: 'a@b.co', password: 'password');

      expect(await api.getCategories(), isA<Ok<Object?>>());
    });

    test('errors never contain tokens from a broken body', () async {
      start();
      server.handlers['/auth/login'] = (_) =>
          http.Response('access-SECRET is not json', 200);

      final result = await auth.login(email: 'a@b.co', password: 'password');

      expect(_errorOf(result), isA<UnexpectedResponseException>());
      expect('$result', isNot(contains('SECRET')));
    });
  });

  group('401 with a session', () {
    test('refreshes once, retries once and stores the new pair', () async {
      startExpired();

      expect(await api.getCategories(), isA<Ok<Object?>>());

      expect(server.requests.map((r) => r.url.path), [
        '/categories',
        '/auth/refresh',
        '/categories',
      ]);
      final refresh = server.to('/auth/refresh').single;
      expect(refresh.headers.containsKey('authorization'), isFalse);
      expect(_refreshTokenOf(refresh), 'refresh-1');
      expect(server.requests.last.headers['authorization'], 'Bearer access-2');
      expect(storage.session!.tokens!.accessToken, 'access-2');
      expect(storage.session!.tokens!.refreshToken, 'refresh-2');
      expect(auth.state.value.status, AuthStatus.signedIn);
    });

    test('concurrent 401s share one refresh', () async {
      startExpired();

      final results = await Future.wait([
        for (var i = 0; i < 5; i++) api.getCategories(),
      ]);

      expect(results, everyElement(isA<Ok<Object?>>()));
      expect(server.to('/auth/refresh'), hasLength(1));
      expect(server.to('/categories'), hasLength(10));
      expect(auth.state.value.status, AuthStatus.signedIn);
    });

    test('a 401 that arrives after the refresh reuses the new token', () async {
      startExpired();
      final gate = Completer<void>();
      server.handlers['/similar-groups'] = (request) async {
        if (request.headers['authorization'] == 'Bearer access-1') {
          await gate.future;
          return _problem(401);
        }
        return _json(const <Object>[]);
      };

      final slow = api.getSimilarGroups();
      expect(await api.getCategories(), isA<Ok<Object?>>());
      gate.complete();

      expect(await slow, isA<Ok<Object?>>());
      expect(server.to('/auth/refresh'), hasLength(1));
      expect(server.requests.last.headers['authorization'], 'Bearer access-2');
    });

    test('a retry that also gets 401 is returned, not repeated', () async {
      start(stored: stored);
      server.handlers['/categories'] = (_) => _problem(401);

      final result = await api.getCategories();

      expect(_errorOf(result), isA<UnauthorizedException>());
      expect(server.to('/categories'), hasLength(2));
      expect(server.to('/auth/refresh'), hasLength(1));
      expect(auth.state.value.status, AuthStatus.signedIn);
    });

    test('a 401 from refresh ends the session for all waiters', () async {
      startExpired();
      server.validRefresh = 'other';

      final results = await Future.wait([
        for (var i = 0; i < 3; i++) api.getCategories(),
      ]);

      for (final result in results) {
        expect(_errorOf(result), isA<UnauthorizedException>());
      }
      expect(server.to('/auth/refresh'), hasLength(1));
      expect(server.to('/categories'), hasLength(3));
      // One event for all of them.
      expect(changes, [const AuthState.signedIn(), expiredState]);
      expect(storage.session!.tokens, isNull);
      // The email stays for the login form, also after a restart.
      expect(storage.session!.email, 'user@example.com');
      expect(auth.savedEmail, 'user@example.com');
    });

    test('a late 401 after the session ended causes no second event', () async {
      startExpired();
      server.validRefresh = 'other';
      final gate = Completer<void>();
      server.handlers['/similar-groups'] = (_) async {
        await gate.future;
        return _problem(401);
      };

      final slow = api.getSimilarGroups();
      await api.getCategories();
      gate.complete();

      expect(_errorOf(await slow), isA<UnauthorizedException>());
      expect(server.to('/auth/refresh'), hasLength(1));
      expect(changes, [const AuthState.signedIn(), expiredState]);
    });

    test('any other refresh answer keeps the tokens', () async {
      final answers = <String, _Handler>{
        'offline': (_) => throw http.ClientException('offline'),
        'timeout': (_) => throw TimeoutException('slow'),
        for (final status in [400, 403, 404, 429, 500, 503])
          '$status': (_) => _problem(status),
        'broken body': (_) => http.Response('oops', 200),
      };
      for (final MapEntry(key: name, value: answer) in answers.entries) {
        startExpired();
        server.handlers['/auth/refresh'] = answer;

        final result = await api.getCategories();

        expect(_errorOf(result), isNot(isA<UnauthorizedException>()));
        expect(changes, [const AuthState.signedIn()], reason: name);
        expect(
          storage.session!.tokens!.refreshToken,
          'refresh-1',
          reason: name,
        );
      }
    });

    test('a network failure or 5xx during refresh keeps the session; the '
        'next request tries again', () async {
      startExpired();

      server.handlers['/auth/refresh'] = (_) =>
          throw http.ClientException('offline');
      expect(_errorOf(await api.getCategories()), isA<NetworkException>());

      server.handlers['/auth/refresh'] = (_) => _problem(503);
      expect(_errorOf(await api.getCategories()), isA<ServerException>());

      expect(auth.state.value.status, AuthStatus.signedIn);
      expect(storage.session!.tokens!.refreshToken, 'refresh-1');

      server.handlers.remove('/auth/refresh');
      expect(await api.getCategories(), isA<Ok<Object?>>());
    });

    test('an unwrapped transport exception is a NetworkException', () async {
      start(transport: (_) => throw const FormatException('tls'));

      expect(_errorOf(await api.getCategories()), isA<NetworkException>());
    });

    test('other errors do not refresh', () async {
      start(stored: stored);
      server.handlers['/categories'] = (_) => _problem(500);

      expect(_errorOf(await api.getCategories()), isA<ServerException>());
      expect(server.requests, hasLength(1));
    });
  });

  group('logout', () {
    test('clears the session and revokes the refresh token', () async {
      start(stored: stored);

      await auth.logout();

      expect(auth.state.value, loggedOutState);
      expect(storage.session, isNull);
      expect(auth.savedEmail, isNull);
      await pumpEventQueue();
      final request = server.to('/auth/logout').single;
      expect(_refreshTokenOf(request), 'refresh-1');
      expect(request.headers.containsKey('authorization'), isFalse);
    });

    test(
      'succeeds without waiting for the server, also when it fails',
      () async {
        for (final handler in <_Handler>[
          (_) => throw http.ClientException('offline'),
          (_) => _problem(500),
          (_) => Completer<http.Response>().future,
        ]) {
          start(stored: stored);
          server.handlers['/auth/logout'] = handler;

          await auth.logout();
          await pumpEventQueue();

          expect(auth.state.value.status, AuthStatus.signedOut);
          expect(storage.session?.tokens, isNull);
        }
      },
    );

    test('without a session calls no server', () async {
      start();
      await auth.logout();
      await pumpEventQueue();
      expect(server.requests, isEmpty);
    });

    test('during a refresh: the new pair is dropped and revoked', () async {
      startExpired();
      final gate = Completer<void>();
      server.handlers['/auth/refresh'] = (request) async {
        await gate.future;
        return server.refresh(request);
      };

      final pending = api.getCategories();
      await pumpEventQueue();
      await auth.logout();
      gate.complete();

      expect(_errorOf(await pending), isA<UnauthorizedException>());
      await pumpEventQueue();
      expect(auth.state.value.status, AuthStatus.signedOut);
      expect(storage.session?.tokens, isNull);
      expect(server.to('/categories'), hasLength(1));
      expect(server.to('/auth/logout').map(_refreshTokenOf), [
        'refresh-1',
        'refresh-2',
      ]);
    });

    test('a write still in progress does not bring the pair back', () async {
      start();
      server.handlers['/auth/login'] = (_) => _pair(1);
      storage.writeGate = Completer();

      final login = auth.login(email: 'a@b.co', password: 'password');
      await pumpEventQueue();
      final logout = auth.logout();
      storage.writeGate!.complete();
      await Future.wait([login, logout]);

      expect(storage.session?.tokens, isNull);
      expect(auth.state.value.status, AuthStatus.signedOut);
    });
  });

  test('a request of an old session is not retried in a new one, and its '
      'failed refresh does not end the new one', () async {
    startExpired();
    final gate = Completer<void>();
    server.handlers['/auth/refresh'] = (_) async {
      await gate.future;
      return _problem(401);
    };
    server.handlers['/auth/login'] = (_) => _pair(8);

    final pending = api.getCategories();
    await pumpEventQueue();
    await auth.logout();
    await auth.login(email: 'other@b.co', password: 'password');
    gate.complete();

    expect(_errorOf(await pending), isA<UnauthorizedException>());
    expect(server.to('/categories'), hasLength(1));
    expect(auth.state.value.status, AuthStatus.signedIn);
    expect(storage.session!.tokens!.accessToken, 'access-8');
  });

  group('account', () {
    test('getAccount maps GET /me', () async {
      start(stored: stored);

      final account = (await auth.getAccount() as Ok<Account>).value;

      expect(account.id, 7);
      expect(account.email, 'user@example.com');
    });

    test('deleteAccount signs out without calling logout', () async {
      start(stored: stored);

      expect(await auth.deleteAccount(), isA<Ok<void>>());

      await pumpEventQueue();
      expect(server.requests.single.method, 'DELETE');
      expect(
        auth.state.value,
        const AuthState.signedOut(SignOutReason.accountDeleted),
      );
      expect(storage.session, isNull);
      expect(auth.savedEmail, isNull);
    });

    test('a session that ends during deleteAccount: deleteNeedsLogin, one '
        'event, email kept', () async {
      startExpired();
      server.validRefresh = 'other';

      final results = await Future.wait([
        api.getCategories(),
        auth.deleteAccount(),
        api.getCategories(),
      ]);

      for (final result in results) {
        expect(_errorOf(result), isA<UnauthorizedException>());
      }
      expect(changes, [
        const AuthState.signedIn(),
        const AuthState.signedOut(SignOutReason.deleteNeedsLogin),
      ]);
      expect(auth.savedEmail, 'user@example.com');
    });

    test('a deletion without an answer is remembered until the session '
        'ends', () async {
      start(stored: stored);
      server.handlers['/me'] = (_) => throw http.ClientException('lost');
      expect(_errorOf(await auth.deleteAccount()), isA<NetworkException>());
      expect(auth.state.value.status, AuthStatus.signedIn);

      server
        ..validAccess = 'other'
        ..validRefresh = 'other';
      await api.getCategories();

      expect(
        auth.state.value,
        const AuthState.signedOut(
          SignOutReason.deleteNeedsLogin,
          deletionUnconfirmed: true,
        ),
      );

      // Not carried over to the next session.
      server.handlers['/auth/login'] = (_) => _pair(3);
      await auth.login(email: 'a@b.co', password: 'password');
      await api.getCategories();
      expect(auth.state.value, expiredState);
    });

    test('getAccount updates the saved email', () async {
      start(
        stored: StoredSession(tokens: stored.tokens, email: 'old@example.com'),
      );

      await auth.getAccount();

      expect(auth.savedEmail, 'user@example.com');
      expect(storage.session!.email, 'user@example.com');
      expect(storage.session!.tokens!.accessToken, 'access-1');
    });

    test('a late getAccount answer does not restore the email after '
        'logout', () async {
      start(stored: stored);
      final gate = Completer<void>();
      server.handlers['/me'] = (_) async {
        await gate.future;
        return _json({'id': 7, 'email': 'user@example.com'});
      };

      final pending = auth.getAccount();
      await pumpEventQueue();
      await auth.logout();
      gate.complete();
      await pending;

      expect(auth.savedEmail, isNull);
      expect(storage.session, isNull);
    });

    test('a failed deleteAccount keeps the session', () async {
      start(stored: stored);
      server.handlers['/me'] = (_) => _problem(500);

      expect(_errorOf(await auth.deleteAccount()), isA<ServerException>());
      expect(auth.state.value.status, AuthStatus.signedIn);
      expect(storage.session?.tokens, isNotNull);
    });
  });
}
