import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import '../models/emergency_model.dart';
import '../models/hospital_model.dart';
import 'api_service.dart';

class HospitalService {
  Future<Map<String, dynamic>> getHospitalDashboardStats() async {
    try {
      final response = await ApiService.dio.get("hospitals/dashboard_stats/");
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<EmergencyModel>> getHospitalEmergencies() async {
    try {
      final response = await ApiService.dio.get("emergencies/");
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
        "emergencies/",
        data: {
          "patient_name": patientName,
          "disease": disease,
          "description": description,
          "amount_needed": amountNeeded,
          "priority": priority,
          // ignore: use_null_aware_elements
          if (doctorId != null) "doctor": doctorId,
        },
      );
      return response.data['id'].toString();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateEmergencyRequest({
    required String id,
    String? patientName,
    String? disease,
    String? description,
    double? amountNeeded,
    String? priority,
    String? doctorId,
  }) async {
    try {
      await ApiService.dio.patch(
        "emergencies/$id/",
        data: {
          if (patientName != null) "patient_name": patientName,
          if (disease != null) "disease": disease,
          if (description != null) "description": description,
          if (amountNeeded != null) "amount_needed": amountNeeded,
          if (priority != null) "priority": priority,
          if (doctorId != null) "doctor": doctorId,
        },
      );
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
        "verify-document/",
        data: {
          "emergency_id": emergencyId,
          "doctor_id": doctorId,
          "document_id": documentId,
        },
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
      String fileName = path.basename(file.path);
      FormData formData = FormData.fromMap({
        "emergency_request": emergencyId,
        "document_type": documentType,
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      await ApiService.dio.post(
        "documents/",
        data: formData,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getOCRHistory() async {
    try {
      final response = await ApiService.dio.get("ocr-results/");
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteOCRResult(String id) async {
    try {
      await ApiService.dio.delete("ocr-results/$id/");
    } catch (e) {
      rethrow;
    }
  }

  Future<HospitalModel> getHospitalProfile() async {
    try {
      final response = await ApiService.dio.get("hospitals/");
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
    String thankYouNote = "",
    File? recoveryImage,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "treatment_summary": summary,
        "extra_expenses": extraExpenses.toString(),
        "thank_you_note": thankYouNote,
        if (recoveryImage != null)
          "recovery_image": await MultipartFile.fromFile(
            recoveryImage.path,
            filename: path.basename(recoveryImage.path),
          ),
      });

      await ApiService.dio.post(
        "emergencies/$id/settle/",
        data: formData,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getReceivedPayments() async {
    try {
      final response = await ApiService.dio.get("hospital/payments/");
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
