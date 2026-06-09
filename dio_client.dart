// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import 'interceptors.dart';

class DioClient {
  static const String baseUrl = 'https://api.koperasi.local/api/v1';

  late Dio dio;

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    dio.interceptors.add(TokenInterceptor());
    dio.interceptors.add(LoggingInterceptor());
    dio.interceptors.add(ErrorInterceptor());
  }
}
