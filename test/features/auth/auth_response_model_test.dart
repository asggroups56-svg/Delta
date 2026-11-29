import 'package:flutter_test/flutter_test.dart';
import 'package:my_template/features/auth/data/model/user_model.dart';

void main() {
  group('AuthResponseModel', () {
    test('parses a successful login response from the API', () {
      final model = AuthResponseModel.fromJson(<String, dynamic>{
        'userId': '6ebc2b3b-8d28-4510-875c-1105e8c3b971',
        'branchId': '278d8944-02af-4c36-a6ea-57f44f35636a',
        'databaseId': '349cde6a-545a-48f5-b8e8-f441398ace35',
        'userName': 'admin',
        'token': 'jwt-token',
        'refreshToken': 'refresh-token',
        'branchName': 'فرع الرياض',
        'databaseDisplayName': 'Delta Remote',
        'dbsDisplayNamesOnly': <String, dynamic>{
          'd6247c71-c9c0-4e66-aea6-13af9482b22d': 'Demo Remote',
          '349cde6a-545a-48f5-b8e8-f441398ace35': 'Delta Remote',
        },
        'success': true,
        'message': 'Valid User.',
      });

      expect(model.isSuccess, isTrue);
      expect(model.token, 'jwt-token');
      expect(model.refreshToken, 'refresh-token');
      expect(model.userId, '6ebc2b3b-8d28-4510-875c-1105e8c3b971');
      expect(model.branchId, '278d8944-02af-4c36-a6ea-57f44f35636a');
      expect(model.databaseId, '349cde6a-545a-48f5-b8e8-f441398ace35');
      expect(model.userName, 'admin');
      expect(model.branchName, 'فرع الرياض');
      expect(model.databaseDisplayName, 'Delta Remote');
      expect(model.dbsDisplayNamesOnly, hasLength(2));
      expect(
        model.dbsDisplayNamesOnly['349cde6a-545a-48f5-b8e8-f441398ace35'],
        'Delta Remote',
      );
      expect(model.message, 'Valid User.');
    });

    test('keeps accepting the legacy isSuccess key', () {
      final model = AuthResponseModel.fromJson(<String, dynamic>{
        'isSuccess': true,
        'token': 'token',
      });

      expect(model.isSuccess, isTrue);
      expect(model.message, isEmpty);
    });

    test('treats a missing or false success flag as failure', () {
      expect(
        AuthResponseModel.fromJson(<String, dynamic>{}).isSuccess,
        isFalse,
      );
      expect(
        AuthResponseModel.fromJson(<String, dynamic>{
          'success': false,
          'message': 'Invalid credentials',
        }).isSuccess,
        isFalse,
      );
    });
  });
}
