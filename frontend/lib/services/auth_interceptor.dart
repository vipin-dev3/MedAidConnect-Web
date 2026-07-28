import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/api_constants.dart';
import '../main.dart';

class AuthInterceptor extends Interceptor {
  static const FlutterSecureStorage storage = FlutterSecureStorage();
  
  // Internal Dio for retries and refresh, to avoid recursive interceptor calls
  final Dio _retryDio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    headers: {"Content-Type": "application/json"},
  ));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // 1. Skip adding token for auth endpoints
    final path = options.path;
    if (path.contains('login/') || path.contains('refresh/')) {
      return handler.next(options);
    }

    final token = await storage.read(key: "access");
    if (token != null) {
      options.headers["Authorization"] = "Bearer $token";
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // 2. Prevent infinite recursion: 
    // - Only handle 401s
    // - Skip if it's already a retry attempt
    // - Skip for login/refresh endpoints to avoid redirect loops on wrong credentials
    if (err.response?.statusCode != 401 || 
        err.requestOptions.extra["isRetry"] == true ||
        err.requestOptions.path.contains('login/') || 
        err.requestOptions.path.contains('refresh/')) {
      return handler.next(err);
    }

    final refreshToken = await storage.read(key: "refresh");
    
    if (refreshToken != null) {
      try {
        debugPrint("AuthInterceptor: Token expired, attempting refresh...");
        
        final response = await _retryDio.post(
          "/refresh/",
          data: {"refresh": refreshToken},
        );
        
        final newAccessToken = response.data["access"];
        await storage.write(key: "access", value: newAccessToken);

        // 3. Clone and retry original request
        final options = err.requestOptions;
        options.headers["Authorization"] = "Bearer $newAccessToken";
        options.extra["isRetry"] = true; // Mark as retry
        
        final responseRetried = await _retryDio.fetch(options);
        return handler.resolve(responseRetried);
      } catch (e) {
        debugPrint("AuthInterceptor: Session expired (Refresh failed). Logging out.");
        await _handleLogout();
        return handler.next(err);
      }
    } else {
      debugPrint("AuthInterceptor: No refresh token. Redirecting to login.");
      await _handleLogout();
      return handler.next(err);
    }
  }

  Future<void> _handleLogout() async {
    await storage.deleteAll();
    // Use the global navigator key to escape the current context and redirect
    navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
  }
}
