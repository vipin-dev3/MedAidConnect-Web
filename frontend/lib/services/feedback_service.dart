import 'package:dio/dio.dart';
import 'api_service.dart';
import 'auth_service.dart';

class FeedbackService {
  Future<Options> _options() async {
    final token = await AuthService.storage.read(key: "access");
    return Options(headers: {"Authorization": "Bearer $token"});
  }

  Future<void> submitFeedback({
    required String subject,
    required String message,
  }) async {
    try {
      await ApiService.dio.post(
        "/feedback/",
        data: {
          "subject": subject,
          "message": message,
        },
        options: await _options(),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getFeedbacks({String? role}) async {
    try {
      final response = await ApiService.dio.get(
        "/feedback/",
        queryParameters: role != null ? {"role": role} : {},
        options: await _options(),
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> respondToFeedback(String id, String response) async {
    try {
      await ApiService.dio.patch(
        "/feedback/$id/",
        data: {
          "admin_response": response,
          "is_read": true,
        },
        options: await _options(),
      );
    } catch (e) {
      rethrow;
    }
  }
}
