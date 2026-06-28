import 'dart:io';

import 'package:dio/dio.dart';
import '../models/emergency_model.dart';
import '../models/hospital_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class HospitalService {
  Future<Options> _options() async {
    final token = await AuthService.storage.read(key: "access");
    return Options(headers: {"Authorization": "Bearer $token"});
  }

  Future<Map<String, dynamic>> getHospitalDashboardStats() async {
    try {
      final emergencies = await getHospitalEmergencies();
      
      double totalRaised = 0;
      int activeCases = 0;
      int pendingOCR = 0;

      for (var e in emergencies) {
        totalRaised += double.tryParse(e.amountRaised) ?? 0;
        if (e.status == "PENDING" || e.status == "APPROVED") {
          activeCases++;
        }
        // Check for specific OCR status if available in model later
      }

      return {
        "active_cases": activeCases,
        "total_raised": totalRaised,
        "pending_ocr": pendingOCR,
      };
    } catch (e) {
      rethrow;
    }
  }

  Future<List<EmergencyModel>> getHospitalEmergencies() async {
    try {
      final response = await ApiService.dio.get(
        "/emergencies/", // Filtering logic to be handled by backend based on user token
        options: await _options(),
      );
      
      return (response.data as List)
          .map((item) => EmergencyModel.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createEmergencyRequest({
    required String patientName,
    required String disease,
    required String description,
    required double amountNeeded,
  }) async {
    try {
      await ApiService.dio.post(
        "/emergencies/",
        data: {
          "patient_name": patientName,
          "disease": disease,
          "description": description,
          "amount_needed": amountNeeded,
          "status": "PENDING",
        },
        options: await _options(),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> uploadMedicalDocument({
    required String emergencyId,
    required String documentType,
    required File file,
  }) async {
    try {
      String fileName = file.path.split('/').last;
      
      FormData formData = FormData.fromMap({
        "emergency_request": emergencyId,
        "document_type": documentType,
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      await ApiService.dio.post(
        "/documents/",
        data: formData,
        options: await _options(),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getOCRHistory() async {
    try {
      final response = await ApiService.dio.get(
        "/ocr-results/",
        options: await _options(),
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<HospitalModel> getHospitalProfile() async {
    try {
      final response = await ApiService.dio.get(
        "/hospitals/",
        options: await _options(),
      );
      // Backend returns list, filter by user is usually handled or we take the first for now if it's hospital user
      final hospitals = (response.data as List);
      return HospitalModel.fromJson(hospitals.first);
    } catch (e) {
      rethrow;
    }
  }
}
