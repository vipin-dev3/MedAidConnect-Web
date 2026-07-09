import 'package:dio/dio.dart';
import 'package:frontend/core/constants/api_constants.dart';
import 'auth_interceptor.dart';

class ApiService {
  static final Dio dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 5),
        headers: {
          "Content-Type": "application/json",
        },
      ),
    );

    dio.interceptors.add(AuthInterceptor());
    
    // Add logging for easier debugging
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print("DIO: $obj"),
    ));

    return dio;
  }
}
