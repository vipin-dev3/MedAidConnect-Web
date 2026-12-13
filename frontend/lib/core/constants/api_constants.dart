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

  // Razorpay (pass via --dart-define=RAZORPAY_KEY=...)
  static const String razorpayKey = String.fromEnvironment(
    'RAZORPAY_KEY',
    defaultValue: '',
  );
}
