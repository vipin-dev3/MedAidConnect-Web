import 'package:dio/dio.dart';
import '../models/notification_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class NotificationService {
  Future<Options> _options() async {
    final token = await AuthService.storage.read(key: "access");
    return Options(headers: {"Authorization": "Bearer $token"});
  }

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await ApiService.dio.get(
        "/notifications/",
        options: await _options(),
      );
      
      return (response.data as List)
          .map((item) => NotificationModel.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await ApiService.dio.patch(
        "/notifications/$id/",
        data: {"is_read": true},
        options: await _options(),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAllAsRead() async {
    try {
      // Assuming a bulk endpoint exists or iterating
      // For now, let's try a custom action if supported, else we might need to update backend
      await ApiService.dio.post(
        "/notifications/mark_all_read/",
        options: await _options(),
      );
    } catch (e) {
      // Fallback: If endpoint doesn't exist, we can't do much without backend change
      // But I'll add the backend action next.
      rethrow;
    }
  }
}
