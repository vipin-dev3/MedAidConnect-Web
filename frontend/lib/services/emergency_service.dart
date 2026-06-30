import 'package:dio/dio.dart';
import '../models/emergency_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class EmergencyService {
  Future<List<EmergencyModel>> getEmergencies() async {
    String? token = await AuthService.storage.read(key: "access");
    Response response = await ApiService.dio.get(
      "/emergencies/",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    List data = response.data;
    return data.map((item) => EmergencyModel.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> getEmergencyDetails(String id) async {
    String? token = await AuthService.storage.read(key: "access");
    Response response = await ApiService.dio.get(
      "/emergencies/$id/",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    return response.data;
  }
}
