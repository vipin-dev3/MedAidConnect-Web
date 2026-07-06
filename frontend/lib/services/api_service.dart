import 'package:dio/dio.dart';
import 'package:frontend/core/constants/api_constants.dart';
import 'auth_interceptor.dart';

class ApiService {
  static final Dio dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          "Content-Type": "application/json",
        },
      ),
    );

    dio.interceptors.add(AuthInterceptor());
    return dio;
  }
}
