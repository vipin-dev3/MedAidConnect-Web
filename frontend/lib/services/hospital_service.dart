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
        totalRaised += e.amountRaised;
        if (e.status == "PENDING" || e.status == "APPROVED" || e.status == "UNDER_REVIEW") {
          activeCases++;
        }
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
        "/emergencies/",
        options: await _options(),
      );
      return (response.data as List)
          .map((item) => EmergencyModel.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<String> createEmergencyRequest({
    required String patientName,
    required String disease,
    required String description,
    required double amountNeeded,
    required String priority,
    String? doctorId,
  }) async {
    try {
      final response = await ApiService.dio.post(
        "/emergencies/",
        data: {
          "patient_name": patientName,
          "disease": disease,
          "description": description,
          "amount_needed": amountNeeded,
          "priority": priority,
          if (doctorId != null) "doctor": doctorId,
        },
        options: await _options(),
      );
      return response.data['id'].toString();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyDocument({
    required String emergencyId,
    required String doctorId,
    required String documentId,
  }) async {
    try {
      final response = await ApiService.dio.post(
        "/verify-document/",
        data: {
          "emergency_id": emergencyId,
          "doctor_id": doctorId,
          "document_id": documentId,
        },
        options: await _options(),
      );
      return response.data;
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

  // Restoring missing method for Phase 3/4 history views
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
      final hospitals = (response.data as List);
      return HospitalModel.fromJson(hospitals.first);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> settleEmergency({
    required String id,
    required String summary,
    required double extraExpenses,
  }) async {
    try {
      await ApiService.dio.post(
        "/emergencies/$id/settle/",
        data: {
          "treatment_summary": summary,
          "extra_expenses": extraExpenses,
        },
        options: await _options(),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getReceivedPayments() async {
    try {
      final response = await ApiService.dio.get(
        "/hospital/payments/",
        options: await _options(),
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
