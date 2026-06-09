// lib/features/auth/data/datasources/auth_remote_datasource.dart

import 'package:dio/dio.dart';
import '../models/login_response_model.dart';

abstract class AuthRemoteDataSource {
  /// Login dengan email dan password
  /// Returns: LoginResponseModel dengan user data dan token
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  });

  /// Refresh token
  Future<AuthTokenModel> refreshToken(String refreshToken);

  /// Logout (invalidate token di server)
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return LoginResponseModel.fromJson(response.data);
      } else {
        throw Exception('Login gagal');
      }
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<AuthTokenModel> refreshToken(String refreshToken) async {
    try {
      final response = await dio.post(
        '/auth/refresh-token',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        return AuthTokenModel.fromJson(response.data);
      } else {
        throw Exception('Token refresh failed');
      }
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await dio.post('/auth/logout');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
