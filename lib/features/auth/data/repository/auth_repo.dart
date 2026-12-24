import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:my_template/core/auth/session_manager.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/network/api_consumer.dart';
import 'package:my_template/core/network/end_points.dart';
import 'package:my_template/core/network/handle_dio_request.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

import '../../../../core/error/failures.dart' hide handleDioRequest;
import '../model/user_model.dart';

abstract interface class AuthRepo {
  Future<Either<Failure, AuthResponseModel>> login({
    required String username,
    required String password,
    required String connectionName,
  });

  /// Calls `POST auth/logout` with `{"connectionName": null}`,
  /// then clears local auth data regardless of the API response.
  Future<Either<Failure, void>> logout();
}

class AuthRepoImpl implements AuthRepo {
  final ApiConsumer apiConsumer;
  final CacheHelper cacheHelper;
  final SessionManager sessionManager;
  AuthRepoImpl(this.apiConsumer, this.cacheHelper, this.sessionManager);

  @override
  Future<Either<Failure, AuthResponseModel>> login({
    required String username,
    required String password,
    required String connectionName,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.login,
          body: {
            'Username': username.trim(),
            'Password': password,
            'AccountCode': connectionName.trim(),
          },
        );
        if (response is! Map) {
          throw ServerFailure(AppLocaleKey.loginInvalidCredentials.tr());
        }
        final authResponse = AuthResponseModel.fromJson(
          Map<String, dynamic>.from(response),
        );
        if (!authResponse.isSuccess) {
          throw ServerFailure(_loginErrorMessage(authResponse.message));
        }
        await sessionManager.saveSession(
          authResponse.toJson(),
          connectionName: connectionName,
        );
        return authResponse;
      },
    );
  }

  @override
  Future<Either<Failure, void>> logout() {
    return handleDioRequest<void>(
      request: () async {
        try {
          await apiConsumer.post(
            EndPoints.logout,
            body: {'connectionName': null},
          );
        } catch (_) {
          // Ignore API errors — always clear local data
        }
        await cacheHelper.clearAuthData();
      },
    );
  }
}

/// The API responds with HTTP 200 and `success: false` when the login is
/// rejected. Its `message` is usually a numeric code (e.g. `"0"`), which is not
/// meaningful to the user, so map it to a readable message.
String _loginErrorMessage(String serverMessage) {
  final message = serverMessage.trim();
  if (message.isEmpty || message == '0' || int.tryParse(message) != null) {
    return AppLocaleKey.loginInvalidCredentials.tr();
  }
  return message;
}
