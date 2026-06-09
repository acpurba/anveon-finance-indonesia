// lib/core/network/interceptors.dart

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

/// Token interceptor untuk menambahkan JWT ke setiap request
class TokenInterceptor extends Interceptor {
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final secureStorage = GetIt.instance<FlutterSecureStorage>();
    final token = await secureStorage.read(key: 'access_token');

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 unauthorized
    if (err.response?.statusCode == 401) {
      // Token expired, trigger token refresh atau logout
      print('❌ Token expired - need to refresh or login again');
    }
    return handler.next(err);
  }
}

/// Logging interceptor untuk debug
class LoggingInterceptor extends Interceptor {
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    print('📤 REQUEST: ${options.method} ${options.path}');
    print('Headers: ${options.headers}');
    if (options.data != null) {
      print('Body: ${options.data}');
    }
    return handler.next(options);
  }

  @override
  Future<void> onResponse(Response response, ResponseInterceptorHandler handler) async {
    print('📥 RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
    return handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    print('❌ ERROR: ${err.message}');
    print('Status Code: ${err.response?.statusCode}');
    return handler.next(err);
  }
}

/// Error handler interceptor
class ErrorInterceptor extends Interceptor {
  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle specific error cases
    if (err.response?.statusCode == 403) {
      print('⛔ Forbidden - Akses ditolak');
    } else if (err.response?.statusCode == 404) {
      print('🔍 Not Found - Resource tidak ditemukan');
    } else if (err.response?.statusCode == 500) {
      print('💥 Server Error');
    }
    return handler.next(err);
  }
}
