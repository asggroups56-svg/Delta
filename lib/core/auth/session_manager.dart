import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cache/shared_pref/shared_pref.dart';
import '../network/contants.dart';
import '../network/end_points.dart';
import '../utils/jwt_token_utils.dart';

/// Outcome of trying to restore the stored session on app start.
enum SessionRestoreStatus {
  /// A usable access token is available (possibly refreshed just now).
  restored,

  /// There is no stored session at all (first launch or after logout).
  noSession,

  /// The stored refresh token was rejected; tokens were cleared.
  expired,

  /// The refresh call could not reach the server. Tokens are kept and the
  /// session is still considered valid, so a later request can refresh it.
  offline,
}

/// Result of a token refresh attempt.
class TokenRefreshResult {
  final String? token;
  final bool isInvalidSession;
  final bool isNetworkError;

  const TokenRefreshResult._({
    this.token,
    this.isInvalidSession = false,
    this.isNetworkError = false,
  });

  const TokenRefreshResult.success(String token) : this._(token: token);

  const TokenRefreshResult.invalidSession() : this._(isInvalidSession: true);

  const TokenRefreshResult.networkError() : this._(isNetworkError: true);

  bool get isSuccess => token != null && token!.isNotEmpty;
}

/// Owns everything related to keeping a user signed in:
///
/// * persists the full login payload together with the tokens,
/// * restores the session on app start through `auth/refreshtoken`,
/// * refreshes an expired access token on a 401 and keeps a single refresh in
///   flight so parallel requests do not rotate the refresh token twice,
/// * publishes an event when the session is definitively gone so the app can
///   return to the login screen.
class SessionManager {
  SessionManager({Dio? refreshClient, CacheHelper? cacheHelper})
    : _cache = cacheHelper ?? CacheHelper(),
      _client = refreshClient ?? _buildRefreshClient();

  final CacheHelper _cache;
  final Dio _client;

  Future<TokenRefreshResult>? _refreshInFlight;
  bool _sessionExpiredNotified = false;
  final StreamController<void> _sessionExpiredController =
      StreamController<void>.broadcast();

  /// Emits when the server rejects the refresh token.
  Stream<void> get onSessionExpired => _sessionExpiredController.stream;

  static Dio _buildRefreshClient() {
    return Dio(
      BaseOptions(
        baseUrl: Constants.baseUrl,
        followRedirects: false,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );
  }

  SharedPreferences get _prefs => CacheHelper.sharedPreferences;

  String get _accessToken =>
      _prefs.getString(CacheHelper.authTokenKey)?.trim() ?? '';

  String get _refreshToken =>
      _prefs.getString(CacheHelper.refreshTokenKey)?.trim() ?? '';

  bool get hasStoredSession =>
      _accessToken.isNotEmpty || _refreshToken.isNotEmpty;

  bool get hasRefreshToken => _refreshToken.isNotEmpty;

  /// Persists the login response and its tokens.
  Future<void> saveSession(
    Map<String, dynamic> session, {
    String? connectionName,
  }) async {
    await _saveTokens(
      accessToken: session['token']?.toString() ?? '',
      refreshToken: session['refreshToken']?.toString() ?? '',
    );
    await _cache.saveData(
      key: CacheHelper.sessionDataKey,
      value: jsonEncode(session),
    );
    if (connectionName != null) {
      await _cache.saveData(
        key: CacheHelper.connectionNameKey,
        value: connectionName,
      );
    }
    _sessionExpiredNotified = false;
  }

  /// Restores the stored session during app start.
  ///
  /// The refresh call rotates the refresh token, so it is always attempted when
  /// one is stored. When the device is offline a still-valid access token is
  /// accepted so the user can keep browsing cached content.
  Future<SessionRestoreStatus> restoreSession() async {
    if (!hasStoredSession) return SessionRestoreStatus.noSession;

    if (_refreshToken.isEmpty) {
      if (!isJwtExpired(_accessToken)) {
        return SessionRestoreStatus.restored;
      }
      await _cache.clearAuthData();
      return SessionRestoreStatus.expired;
    }

    final result = await refreshAccessToken(notifyOnExpiry: false);
    if (result.isSuccess) return SessionRestoreStatus.restored;
    if (result.isNetworkError) {
      return isJwtExpired(_accessToken)
          ? SessionRestoreStatus.offline
          : SessionRestoreStatus.restored;
    }
    return SessionRestoreStatus.expired;
  }

  /// Refreshes the access token, sharing one network call between callers.
  ///
  /// Set [forceRefresh] when the server just rejected the current access token
  /// (HTTP 401) so an unexpired-looking token is not reused.
  Future<TokenRefreshResult> refreshAccessToken({
    bool notifyOnExpiry = true,
    bool forceRefresh = false,
  }) {
    final pending = _refreshInFlight;
    if (pending != null) return pending;

    final future = _performRefresh(
      notifyOnExpiry: notifyOnExpiry,
      forceRefresh: forceRefresh,
    );
    _refreshInFlight = future;
    unawaited(
      future
          .whenComplete(() {
            if (identical(_refreshInFlight, future)) {
              _refreshInFlight = null;
            }
          })
          .catchError((Object _) => const TokenRefreshResult.networkError()),
    );
    return future;
  }

  Future<TokenRefreshResult> _performRefresh({
    required bool notifyOnExpiry,
    required bool forceRefresh,
  }) async {
    final refreshToken = _refreshToken;

    // No refresh token: a still-valid access token is the best we can do.
    if (refreshToken.isEmpty) {
      if (!forceRefresh && !isJwtExpired(_accessToken)) {
        return TokenRefreshResult.success(_accessToken);
      }
      await _invalidateSession(notify: notifyOnExpiry);
      return const TokenRefreshResult.invalidSession();
    }

    try {
      final response = await _client.post<dynamic>(
        EndPoints.refreshToken,
        // The API expects a raw JSON string body, e.g. `"token=="`.
        data: jsonEncode(refreshToken),
        options: Options(
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
      );

      final body = _asJsonMap(response.data);
      final newToken = body?['token']?.toString().trim() ?? '';
      if (newToken.isEmpty) {
        await _invalidateSession(notify: notifyOnExpiry);
        return const TokenRefreshResult.invalidSession();
      }

      final rotatedRefresh = body?['refreshToken']?.toString().trim() ?? '';
      final newRefreshToken = rotatedRefresh.isEmpty
          ? refreshToken
          : rotatedRefresh;

      await _saveTokens(accessToken: newToken, refreshToken: newRefreshToken);
      await _updateStoredSession(
        accessToken: newToken,
        refreshToken: newRefreshToken,
      );
      _sessionExpiredNotified = false;
      return TokenRefreshResult.success(newToken);
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (_isInvalidRefreshStatus(statusCode)) {
        await _invalidateSession(notify: notifyOnExpiry);
        return const TokenRefreshResult.invalidSession();
      }
      debugPrint(
        'SessionManager: refresh failed (${error.type}) — keeping session.',
      );
      return const TokenRefreshResult.networkError();
    } catch (error) {
      debugPrint('SessionManager: refresh failed — $error');
      return const TokenRefreshResult.networkError();
    }
  }

  bool _isInvalidRefreshStatus(int? statusCode) =>
      statusCode == 400 || statusCode == 401 || statusCode == 403;

  Future<void> _saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _cache.saveData(key: CacheHelper.authTokenKey, value: accessToken);
    await _cache.saveData(
      key: CacheHelper.refreshTokenKey,
      value: refreshToken,
    );
  }

  Future<void> _updateStoredSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    final raw = _prefs.getString(CacheHelper.sessionDataKey);
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final session = Map<String, dynamic>.from(decoded);
      session['token'] = accessToken;
      session['refreshToken'] = refreshToken;
      await _cache.saveData(
        key: CacheHelper.sessionDataKey,
        value: jsonEncode(session),
      );
    } catch (error) {
      debugPrint('SessionManager: could not update stored session — $error');
    }
  }

  Future<void> _invalidateSession({required bool notify}) async {
    await _cache.clearAuthData();
    if (notify && !_sessionExpiredNotified) {
      _sessionExpiredNotified = true;
      _sessionExpiredController.add(null);
    }
  }

  Map<String, dynamic>? _asJsonMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
