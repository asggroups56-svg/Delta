// lib/features/auth/data/model/user_model.dart

import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String? mobileVerifiedAt;
  final String photoProfile;
  final String status;
  final int isAvailable;
  final String createdAt;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.mobileVerifiedAt,
    required this.photoProfile,
    required this.status,
    required this.isAvailable,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    email: json['email'] as String,
    mobile: json['mobile'] as String,
    mobileVerifiedAt: json['mobile_verified_at'] as String?,
    photoProfile: json['photo_profile'] as String? ?? '',
    status: json['status'] as String,
    // trim key to handle any trailing spaces
    isAvailable: json['is_available'] is int
        ? json['is_available'] as int
        : (json['is_available '] as int? ?? 0),
    createdAt: json['created_at'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'mobile': mobile,
    'mobile_verified_at': mobileVerifiedAt,
    'photo_profile': photoProfile,
    'status': status,
    'is_available': isAvailable,
    'created_at': createdAt,
  };

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    mobile,
    mobileVerifiedAt,
    photoProfile,
    status,
    isAvailable,
    createdAt,
  ];
}

class AuthResponseModel extends Equatable {
  final String token;
  final String refreshToken;
  final bool isSuccess;
  final String userId;
  final String message;
  final String branchId;
  final String databaseId;
  final String userName;
  final String branchName;
  final String databaseDisplayName;
  final Map<String, String> dbsDisplayNamesOnly;

  const AuthResponseModel({
    required this.token,
    required this.refreshToken,
    required this.isSuccess,
    required this.userId,
    required this.message,
    this.branchId = '',
    this.databaseId = '',
    this.userName = '',
    this.branchName = '',
    this.databaseDisplayName = '',
    this.dbsDisplayNamesOnly = const <String, String>{},
  });

  /// Alias matching the API's `success` field name.
  bool get success => isSuccess;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final rawDisplayNames = json['dbsDisplayNamesOnly'];

    return AuthResponseModel(
      token: _asString(json['token']),
      refreshToken: _asString(json['refreshToken']),
      // The API returns `success`; older payloads used `isSuccess`.
      isSuccess: _asBool(json['success'] ?? json['isSuccess']),
      userId: _asString(json['userId']),
      message: _asString(json['message']),
      branchId: _asString(json['branchId']),
      databaseId: _asString(json['databaseId']),
      userName: _asString(json['userName']),
      branchName: _asString(json['branchName']),
      databaseDisplayName: _asString(json['databaseDisplayName']),
      dbsDisplayNamesOnly: rawDisplayNames is Map
          ? rawDisplayNames.map(
              (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
            )
          : const <String, String>{},
    );
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'refreshToken': refreshToken,
    'success': isSuccess,
    'userId': userId,
    'message': message,
    'branchId': branchId,
    'databaseId': databaseId,
    'userName': userName,
    'branchName': branchName,
    'databaseDisplayName': databaseDisplayName,
    'dbsDisplayNamesOnly': dbsDisplayNamesOnly,
  };

  @override
  List<Object?> get props => [
    token,
    refreshToken,
    isSuccess,
    userId,
    message,
    branchId,
    databaseId,
    userName,
    branchName,
    databaseDisplayName,
    dbsDisplayNamesOnly,
  ];
}

String _asString(dynamic value) => value?.toString() ?? '';

bool _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.toLowerCase();
    return normalized == 'true' || normalized == '1';
  }
  return false;
}
