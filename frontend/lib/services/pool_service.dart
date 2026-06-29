import 'package:dio/dio.dart';
import 'api_service.dart';
import 'auth_service.dart';

class PoolService {
  Future<Options> _options() async {
    final token = await AuthService.storage.read(key: "access");
    return Options(headers: {"Authorization": "Bearer $token"});
  }

  Future<Map<String, dynamic>> getPoolStatus() async {
    try {
      final response = await ApiService.dio.get(
        "/pool/status/",
        options: await _options(),
      );
      return response.data;
    } catch (e) {
      // Fallback for demo if backend is not reachable
      return {
        "current_balance": 245780.0,
        "fill_percentage": 12.5,
        "max_capacity": 2000000.0,
      };
    }
  }
}
