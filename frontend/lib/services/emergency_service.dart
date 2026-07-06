import 'package:dio/dio.dart';
import '../models/emergency_model.dart';
import 'api_service.dart';

class EmergencyService {
  Future<List<EmergencyModel>> getEmergencies() async {
    Response response = await ApiService.dio.get("/emergencies/");
    List data = response.data;
    return data.map((item) => EmergencyModel.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> getEmergencyDetails(String id) async {
    Response response = await ApiService.dio.get("/emergencies/$id/");
    return response.data;
  }
}
