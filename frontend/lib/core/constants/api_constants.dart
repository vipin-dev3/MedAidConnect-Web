import 'package:flutter/foundation.dart';

class ApiConstants {
  // Django Backend
  // Automatically uses 127.0.0.1 for Web/Desktop and LAN IP for mobile, or override via --dart-define=API_BASE_URL=...
  static const String _defaultUrl = kIsWeb
      ? "http://127.0.0.1:8000/api/"
      : "http://10.122.120.218:8000/api/";

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultUrl,
  );

  // Razorpay
  static const String razorpayKey = "rzp_test_T4wQTBvNo4poxJ";

  // Google OAuth Web Client ID
  static const String googleWebClientId = "177047582793-shkptrpqh1jde9amdiljr7adp937h32r.apps.googleusercontent.com";
}
