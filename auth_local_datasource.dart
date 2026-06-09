// lib/features/auth/data/datasources/auth_local_datasource.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/login_response_model.dart';
import '../../domain/entities/user_entity.dart';
import 'dart:convert';

abstract class AuthLocalDataSource {
  /// Simpan token secara aman
  Future<void> saveToken(AuthTokenModel token);

  /// Ambil token dari secure storage
  Future<AuthTokenModel?> getToken();

  /// Hapus token
  Future<void> deleteToken();

  /// Simpan user data
  Future<void> saveUser(UserModel user);

  /// Ambil user data
  Future<UserModel?> getUser();

  /// Hapus user data
  Future<void> deleteUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  final SharedPreferences prefs;

  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _expiresAtKey = 'token_expires_at';
  static const String _userKey = 'current_user';

  AuthLocalDataSourceImpl({
    required this.secureStorage,
    required this.prefs,
  });

  @override
  Future<void> saveToken(AuthTokenModel token) async {
    try {
      // Simpan token di secure storage
      await secureStorage.write(
        key: _tokenKey,
        value: token.accessToken,
      );
      await secureStorage.write(
        key: _refreshTokenKey,
        value: token.refreshToken,
      );

      // Simpan waktu expire di shared preferences
      await prefs.setString(
        _expiresAtKey,
        token.expiresAt.toIso8601String(),
      );
    } catch (e) {
      throw Exception('Gagal menyimpan token: $e');
    }
  }

  @override
  Future<AuthTokenModel?> getToken() async {
    try {
      final accessToken = await secureStorage.read(key: _tokenKey);
      final refreshToken = await secureStorage.read(key: _refreshTokenKey);
      final expiresAtStr = prefs.getString(_expiresAtKey);

      if (accessToken == null || refreshToken == null) {
        return null;
      }

      return AuthTokenModel(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: DateTime.parse(expiresAtStr ?? DateTime.now().toIso8601String()),
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await secureStorage.delete(key: _tokenKey);
      await secureStorage.delete(key: _refreshTokenKey);
      await prefs.remove(_expiresAtKey);
    } catch (e) {
      throw Exception('Gagal menghapus token: $e');
    }
  }

  @override
  Future<void> saveUser(UserModel user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_userKey, userJson);
    } catch (e) {
      throw Exception('Gagal menyimpan user: $e');
    }
  }

  @override
  Future<UserModel?> getUser() async {
    try {
      final userJson = prefs.getString(_userKey);
      if (userJson == null) return null;

      return UserModel.fromJson(jsonDecode(userJson));
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> deleteUser() async {
    try {
      await prefs.remove(_userKey);
    } catch (e) {
      throw Exception('Gagal menghapus user: $e');
    }
  }
}
