import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../auth/session_manager.dart';
import '../cache/shared_pref/shared_pref.dart';
import '../utils/common_methods.dart';
import 'end_points.dart';
import 'status_code.dart';

class AppInterceptors extends Interceptor {
  AppInterceptors({required this.dio, required this.sessionManager});

  static const String _authorizationScheme = 'Bearer';
  static const String _retryExtraKey = 'auth_retry_attempted';

  final Dio dio;
  final SessionManager sessionManager;
  static bool isInternet = true;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    isInternet = true;
    debugPrint('REQUEST[${options.method}] => PATH: ${options.path}');

    options.headers['Content-Type'] ??= 'application/json';
    options.headers['Accept'] ??= 'application/json';
    if (!_isAuthEndpoint(options.path)) {
      final token = CacheHelper.sharedPreferences
          .getString(CacheHelper.authTokenKey)
          ?.trim();
      if (token != null && token.isNotEmpty) {
        final tokenValue = token
            .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
            .trim();
        if (tokenValue.isNotEmpty) {
          options.headers['Authorization'] =
              '$_authorizationScheme $tokenValue';
        }
      }
    }

    // Check internet connectivity before sending request.
    if (!await CommonMethods.hasConnection()) {
      isInternet = false;
      return handler.reject(
        DioException(
          requestOptions: options,
          error: 'No Internet Connection',
          type: DioExceptionType.connectionError,
        ),
      );
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint(
      'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
    );

    super.onResponse(response, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    debugPrint(
      'ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}',
    );

    final shouldRefresh =
        err.response?.statusCode == StatusCode.unauthorized &&
        !_isAuthEndpoint(err.requestOptions.path) &&
        err.requestOptions.extra[_retryExtraKey] != true;

    if (!shouldRefresh) {
      handler.next(err);
      return;
    }

    final refreshResult = await sessionManager.refreshAccessToken(
      forceRefresh: true,
    );
    final newToken = refreshResult.token;
    if (!refreshResult.isSuccess || newToken == null) {
      handler.next(err);
      return;
    }

    final retryOptions = err.requestOptions.copyWith(
      headers: {
        ...err.requestOptions.headers,
        'Authorization': '$_authorizationScheme $newToken',
      },
      extra: {...err.requestOptions.extra, _retryExtraKey: true},
    );

    try {
      final retriedResponse = await dio.fetch<dynamic>(retryOptions);
      handler.resolve(retriedResponse);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (error) {
      handler.next(
        DioException(
          requestOptions: retryOptions,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  bool _isAuthEndpoint(String path) {
    final normalized = path.toLowerCase().split('?').first;
    return normalized.endsWith(EndPoints.login.toLowerCase()) ||
        normalized.endsWith(EndPoints.refreshToken.toLowerCase()) ||
        normalized.endsWith(EndPoints.logout.toLowerCase());
  }
}
