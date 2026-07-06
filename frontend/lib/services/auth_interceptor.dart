import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';
import '../main.dart';

class AuthInterceptor extends Interceptor {
  static const FlutterSecureStorage storage = FlutterSecureStorage();
  final Dio _dio = Dio(BaseOptions(baseUrl: ApiService.dio.options.baseUrl));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await storage.read(key: "access");
    if (token != null) {
      options.headers["Authorization"] = "Bearer $token";
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = await storage.read(key: "refresh");
      if (refreshToken != null) {
        try {
          final response = await _dio.post(
            "/refresh/",
            data: {"refresh": refreshToken},
          );
          
          final newAccessToken = response.data["access"];
          await storage.write(key: "access", value: newAccessToken);

          // Retry the original request with the new token
          final options = err.requestOptions;
          options.headers["Authorization"] = "Bearer $newAccessToken";
          
          // Use ApiService.dio to fetch with new headers
          final clonedRequest = await ApiService.dio.fetch(options);
          return handler.resolve(clonedRequest);
        } catch (e) {
          debugPrint("Refresh token expired or invalid. Logging out.");
          await storage.deleteAll();
          
          // Redirect to Login
          navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
        }
      } else {
        // No refresh token, just log out
        await storage.deleteAll();
        navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
    return handler.next(err);
  }
}
