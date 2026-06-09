// lib/features/auth/data/models/login_response_model.dart

import 'package:flutter/foundation.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/auth_token_entity.dart';
import '../../../../core/models/user_role.dart';

class AuthTokenModel extends AuthTokenEntity {
  const AuthTokenModel({
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
  }) : super(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresAt: expiresAt,
  );

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      expiresAt: DateTime.now().add(
        Duration(seconds: json['expires_in'] ?? 3600),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toIso8601String(),
  };
}

class UserModel extends UserEntity {
  const UserModel({
    required String id,
    required String email,
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    String? branchId,
    String? branchName,
    required bool isActive,
    required DateTime createdAt,
  }) : super(
    id: id,
    email: email,
    fullName: fullName,
    phoneNumber: phoneNumber,
    role: role,
    branchId: branchId,
    branchName: branchName,
    isActive: isActive,
    createdAt: createdAt,
  );

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      role: UserRole.fromString(json['role']) ?? UserRole.customer,
      branchId: json['branch_id'],
      branchName: json['branch_name'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'full_name': fullName,
    'phone_number': phoneNumber,
    'role': role.toStringValue(),
    'branch_id': branchId,
    'branch_name': branchName,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
  };
}

class LoginResponseModel {
  final UserModel user;
  final AuthTokenModel token;

  LoginResponseModel({
    required this.user,
    required this.token,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      user: UserModel.fromJson(json['user'] ?? {}),
      token: AuthTokenModel.fromJson(json['token'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'token': token.toJson(),
  };
}
