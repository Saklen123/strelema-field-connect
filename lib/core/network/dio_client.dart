import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

import 'mock_api_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio create({required MockApiInterceptor mockApiInterceptor}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: AppConstants.connectionTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        sendTimeout: AppConstants.sendTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );

    // All requests are handled locally.
    dio.interceptors.add(mockApiInterceptor);

    return dio;
  }
}
