import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/core/auth/session_manager.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/network/end_points.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

SessionManager _managerWith(_FakeHttpAdapter adapter) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.test/',
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  dio.httpClientAdapter = adapter;
  return SessionManager(refreshClient: dio);
}

String _jwtWithExpiry({required DateTime expiresAt}) {
  final payload = base64Url
      .encode(
        utf8.encode(
          jsonEncode({'exp': expiresAt.millisecondsSinceEpoch ~/ 1000}),
        ),
      )
      .replaceAll('=', '');
  return 'eyJhbGciOiJIUzI1NiJ9.$payload.signature';
}

SharedPreferences get _prefs => CacheHelper.sharedPreferences;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CacheHelper().init();
  });

  group('saveSession', () {
    test('stores tokens, the full payload and the connection name', () async {
      final manager = _managerWith(
        _FakeHttpAdapter((_) async => _jsonResponse({})),
      );

      await manager.saveSession({
        'token': 'access-1',
        'refreshToken': 'refresh-1',
        'userName': 'admin',
        'branchName': 'Riyadh',
      }, connectionName: 'delta');

      expect(_prefs.getString(CacheHelper.authTokenKey), 'access-1');
      expect(_prefs.getString(CacheHelper.refreshTokenKey), 'refresh-1');
      expect(_prefs.getString(CacheHelper.connectionNameKey), 'delta');
      final stored =
          jsonDecode(_prefs.getString(CacheHelper.sessionDataKey)!)
              as Map<String, dynamic>;
      expect(stored['userName'], 'admin');
      expect(stored['branchName'], 'Riyadh');
    });
  });

  group('refreshAccessToken', () {
    test('rotates both tokens and updates the stored session', () async {
      await CacheHelper().saveData(
        key: CacheHelper.authTokenKey,
        value: 'expired-access',
      );
      await CacheHelper().saveData(
        key: CacheHelper.refreshTokenKey,
        value: 'refresh-one',
      );
      await CacheHelper().saveData(
        key: CacheHelper.sessionDataKey,
        value: jsonEncode({
          'token': 'expired-access',
          'refreshToken': 'refresh-one',
          'userName': 'admin',
        }),
      );

      final adapter = _FakeHttpAdapter((options) async {
        expect(options.path, EndPoints.refreshToken);
        // The API expects a raw JSON string, not an object.
        expect(options.data, jsonEncode('refresh-one'));
        return _jsonResponse({
          'token': 'fresh-access',
          'refreshToken': 'refresh-two',
        });
      });
      final manager = _managerWith(adapter);

      final result = await manager.refreshAccessToken();

      expect(result.isSuccess, isTrue);
      expect(result.token, 'fresh-access');
      expect(_prefs.getString(CacheHelper.authTokenKey), 'fresh-access');
      expect(_prefs.getString(CacheHelper.refreshTokenKey), 'refresh-two');
      final stored =
          jsonDecode(_prefs.getString(CacheHelper.sessionDataKey)!)
              as Map<String, dynamic>;
      expect(stored['token'], 'fresh-access');
      expect(stored['refreshToken'], 'refresh-two');
      expect(stored['userName'], 'admin');
    });

    test('shares a single network call between concurrent callers', () async {
      await CacheHelper().saveData(
        key: CacheHelper.refreshTokenKey,
        value: 'refresh-one',
      );

      final completer = Completer<ResponseBody>();
      final adapter = _FakeHttpAdapter((_) => completer.future);
      final manager = _managerWith(adapter);

      final first = manager.refreshAccessToken();
      final second = manager.refreshAccessToken();

      // Let Dio reach the adapter.
      for (
        var attempt = 0;
        attempt < 20 && adapter.requests.isEmpty;
        attempt++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      expect(adapter.requests, hasLength(1));

      completer.complete(
        _jsonResponse({'token': 'fresh', 'refreshToken': 'rotated'}),
      );
      final results = await Future.wait([first, second]);

      expect(results.every((result) => result.token == 'fresh'), isTrue);
      expect(adapter.requests, hasLength(1));
    });

    test(
      'clears the session and emits once when the token is rejected',
      () async {
        await CacheHelper().saveData(
          key: CacheHelper.authTokenKey,
          value: 'expired-access',
        );
        await CacheHelper().saveData(
          key: CacheHelper.refreshTokenKey,
          value: 'stale-refresh',
        );

        final adapter = _FakeHttpAdapter(
          (_) async => _jsonResponse({
            'message': 'Invalid refresh token.',
          }, statusCode: 401),
        );
        final manager = _managerWith(adapter);

        var expiredEvents = 0;
        final subscription = manager.onSessionExpired.listen(
          (_) => expiredEvents++,
        );

        final first = await manager.refreshAccessToken();
        final second = await manager.refreshAccessToken();
        await Future<void>.delayed(Duration.zero);

        expect(first.isInvalidSession, isTrue);
        expect(second.isInvalidSession, isTrue);
        expect(_prefs.getString(CacheHelper.authTokenKey), isNull);
        expect(_prefs.getString(CacheHelper.refreshTokenKey), isNull);
        expect(expiredEvents, 1);

        await subscription.cancel();
      },
    );

    test(
      'keeps the session when the request cannot reach the server',
      () async {
        await CacheHelper().saveData(
          key: CacheHelper.authTokenKey,
          value: 'expired-access',
        );
        await CacheHelper().saveData(
          key: CacheHelper.refreshTokenKey,
          value: 'refresh-one',
        );

        final adapter = _FakeHttpAdapter(
          (options) async => throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          ),
        );
        final manager = _managerWith(adapter);

        final result = await manager.refreshAccessToken();

        expect(result.isNetworkError, isTrue);
        expect(_prefs.getString(CacheHelper.authTokenKey), 'expired-access');
        expect(_prefs.getString(CacheHelper.refreshTokenKey), 'refresh-one');
      },
    );

    test('clears a token-only session when the server rejects it', () async {
      await CacheHelper().saveData(
        key: CacheHelper.authTokenKey,
        value: _jwtWithExpiry(
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );

      final manager = _managerWith(
        _FakeHttpAdapter((_) async => _jsonResponse({})),
      );

      final result = await manager.refreshAccessToken(forceRefresh: true);

      expect(result.isInvalidSession, isTrue);
      expect(_prefs.getString(CacheHelper.authTokenKey), isNull);
    });
  });

  group('restoreSession', () {
    test('returns noSession without tokens', () async {
      final manager = _managerWith(
        _FakeHttpAdapter((_) async => _jsonResponse({})),
      );

      expect(await manager.restoreSession(), SessionRestoreStatus.noSession);
    });

    test('refreshes and returns restored', () async {
      await CacheHelper().saveData(
        key: CacheHelper.refreshTokenKey,
        value: 'refresh-one',
      );

      final manager = _managerWith(
        _FakeHttpAdapter(
          (_) async =>
              _jsonResponse({'token': 'fresh', 'refreshToken': 'refresh-two'}),
        ),
      );

      expect(await manager.restoreSession(), SessionRestoreStatus.restored);
      expect(_prefs.getString(CacheHelper.authTokenKey), 'fresh');
    });

    test(
      'returns expired and stays silent when the token is rejected',
      () async {
        await CacheHelper().saveData(
          key: CacheHelper.refreshTokenKey,
          value: 'stale-refresh',
        );

        final manager = _managerWith(
          _FakeHttpAdapter(
            (_) async => _jsonResponse({
              'message': 'Invalid refresh token.',
            }, statusCode: 401),
          ),
        );

        var expiredEvents = 0;
        final subscription = manager.onSessionExpired.listen(
          (_) => expiredEvents++,
        );

        expect(await manager.restoreSession(), SessionRestoreStatus.expired);
        await Future<void>.delayed(Duration.zero);
        expect(expiredEvents, 0);

        await subscription.cancel();
      },
    );

    test('restores a still-valid access token while offline', () async {
      await CacheHelper().saveData(
        key: CacheHelper.authTokenKey,
        value: _jwtWithExpiry(
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      await CacheHelper().saveData(
        key: CacheHelper.refreshTokenKey,
        value: 'refresh-one',
      );

      final manager = _managerWith(
        _FakeHttpAdapter(
          (options) async => throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          ),
        ),
      );

      expect(await manager.restoreSession(), SessionRestoreStatus.restored);
      expect(_prefs.getString(CacheHelper.refreshTokenKey), 'refresh-one');
    });

    test(
      'returns offline when the token is expired and the server is unreachable',
      () async {
        await CacheHelper().saveData(
          key: CacheHelper.authTokenKey,
          value: _jwtWithExpiry(
            expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        );
        await CacheHelper().saveData(
          key: CacheHelper.refreshTokenKey,
          value: 'refresh-one',
        );

        final manager = _managerWith(
          _FakeHttpAdapter(
            (options) async => throw DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            ),
          ),
        );

        expect(await manager.restoreSession(), SessionRestoreStatus.offline);
        expect(_prefs.getString(CacheHelper.refreshTokenKey), 'refresh-one');
      },
    );
  });
}
