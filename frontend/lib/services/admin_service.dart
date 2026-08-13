import 'package:flutter/foundation.dart';
import '../models/emergency_model.dart';
import '../models/hospital_model.dart';
import 'api_service.dart';

class AdminService {
  Future<Map<String, dynamic>> getPlatformStats() async {
    try {
      final results = await Future.wait([
        ApiService.dio.get("hospitals/"),
        ApiService.dio.get("emergencies/"),
        ApiService.dio.get("pool/status/"),
      ]);

      final hospitals = results[0].data as List;
      final emergencies = results[1].data as List;
      final poolData = results[2].data as Map<String, dynamic>;

      return {
        "total_hospitals": hospitals.length,
        "verified_hospitals": hospitals.where((h) => h['verified'] == true).length,
        "total_emergencies": emergencies.length,
        "pending_emergencies": emergencies.where((e) => e['status'] == 'PENDING').length,
        "active_emergencies": emergencies.where((e) => e['status'] == 'APPROVED').length,
        "pool_balance": poolData['current_balance'],
        "total_pool_donations": poolData['total_received'],
        "total_disbursed": poolData['total_disbursed'],
      };
    } catch (e) {
      rethrow;
    }
  }

  Future<List<HospitalModel>> getAllHospitals() async {
    try {
      final response = await ApiService.dio.get("hospitals/");
      return (response.data as List).map((e) => HospitalModel.fromJson(e)).toList();
    } catch (e) {
      return [
        HospitalModel(
          id: "1",
          name: "Apollo Hospital",
          address: "New Delhi",
          registrationNumber: "REG123",
          contactEmail: "contact@apollo.com",
          contactPhone: "9876543210",
          verified: true,
        ),
        HospitalModel(
          id: "2",
          name: "Manipal Hospital",
          address: "Bangalore",
          registrationNumber: "REG456",
          contactEmail: "contact@manipal.com",
          contactPhone: "9876543211",
          verified: true,
        ),
      ];
    }
  }

  Future<List<EmergencyModel>> getAllEmergencies() async {
    final response = await ApiService.dio.get("emergencies/");
    return (response.data as List).map((e) => EmergencyModel.fromJson(e)).toList();
  }

  Future<void> updateEmergencyStatus(String id, String status) async {
    final action = status == "APPROVED" ? "approve" : "reject";
    await ApiService.dio.post(
      "emergencies/$id/$action/",
      data: status == "REJECTED" ? {"reason": "Administrative rejection"} : {},
    );
  }

  Future<void> verifyHospital(String id, bool status) async {
    final action = status ? "approve" : "reject";
    await ApiService.dio.post(
      "hospitals/$id/$action/",
      data: status ? {} : {"reason": "Administrative rejection"},
    );
  }

  Future<void> approveHospital(String id) async {
    await ApiService.dio.post("hospitals/$id/approve/");
  }

  Future<void> rejectHospital(String id, String reason) async {
    await ApiService.dio.post("hospitals/$id/reject/", data: {"reason": reason});
  }

  Future<List<Map<String, dynamic>>> getAuditLogs() async {
    try {
      final response = await ApiService.dio.get("audit-logs/");
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      return [
        {
          "action": "Hospital Verified",
          "actor_name": "Admin",
          "entity_type": "Hospital",
          "created_at": DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
          "details": {"hospital": "Apollo Hospital"}
        },
        {
          "action": "Emergency Approved",
          "actor_name": "Admin",
          "entity_type": "Emergency",
          "created_at": DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
          "details": {"case": "Cardiac Surgery"}
        }
      ];
    }
  }

  Future<List<EmergencyModel>> getPendingReviewQueue() async {
    try {
      final response = await ApiService.dio.get("/emergencies/?status=UNDER_REVIEW");
      return (response.data as List).map((e) => EmergencyModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<EmergencyModel>> getReviewAnalyticsQueue({String status = "UNDER_REVIEW"}) async {
    try {
      String url = "emergencies/";
      if (status.isNotEmpty) {
        url += "?status=$status";
      }
      
      final response = await ApiService.dio.get(url);
      debugPrint("ReviewQueue API: URL=$url, StatusCode=${response.statusCode}");
      
      final dynamic data = response.data;
      List<dynamic> items = [];
      
      if (data is List) {
        items = data;
      } else if (data is Map) {
        debugPrint("ReviewQueue API: Data is Map. Keys: ${data.keys.toList()}");
        if (data['results'] is List) {
          items = data['results'] as List;
        } else if (data['data'] is List) {
          items = data['data'] as List;
        } else if (data['items'] is List) {
          items = data['items'] as List;
        } else if (data.isEmpty) {
          debugPrint("ReviewQueue API: Data Map is empty");
        } else {
          // If the map itself is the item? No, usually it's a list. 
          // But let's check if it has id, which would mean it's a single item (unlikely for this endpoint)
          if (data.containsKey('id')) {
            items = [data];
          }
        }
      }

      debugPrint("ReviewQueue API: Processing ${items.length} items for status: $status");
      
      List<EmergencyModel> parsedResults = [];
      for (var item in items) {
        try {
          if (item == null || item is! Map) continue;
          final Map<String, dynamic> map = Map<String, dynamic>.from(item);
          parsedResults.add(EmergencyModel.fromJson(map));
        } catch (e) {
          debugPrint("ReviewQueue API: Parsing item failed: $e");
        }
      }
      
      return parsedResults;
    } catch (e) {
      debugPrint("ReviewQueue API Global Error: $e");
      return [];
    }
  }

  Future<void> submitReviewDecision(
    String id, 
    bool approved, 
    String notes, {
    int? score,
    String? patientName,
    String? disease,
    double? amount,
    String? doctorName,
    String? priority,
  }) async {
    try {
      final action = approved ? "approve" : "reject";
      await ApiService.dio.post(
        "emergencies/$id/$action/",
        data: {
          if (!approved) "reason": notes,
          if (approved && score != null) "verification_score": score,
          if (approved && patientName != null) "patient_name": patientName,
          if (approved && disease != null) "disease": disease,
          if (approved && amount != null) "amount_needed": amount,
          if (approved && doctorName != null) "doctor_name": doctorName,
          if (approved && priority != null) "priority": priority,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getOCRResultsByEmergency(String emergencyId) async {
    try {
      final response = await ApiService.dio.get("emergencies/$emergencyId/");
      final data = response.data;
      
      List<Map<String, dynamic>> results = [];
      
      if (data['documents'] != null) {
        results.addAll((data['documents'] as List)
            .where((doc) => doc['ocr_result'] != null)
            .map((doc) => doc['ocr_result'] as Map<String, dynamic>));
      }
      
      if (data['verification_record'] != null) {
        results.add(data['verification_record'] as Map<String, dynamic>);
      }
      
      return results;
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getOCRResults(String documentId) async {
    final response = await ApiService.dio.get("ocr-results/");
    final results = response.data as List;
    return results.firstWhere((r) => r['document'] == documentId, orElse: () => {});
  }

  Future<void> approveEmergencyRequest(String id) async {
    await updateEmergencyStatus(id, "APPROVED");
  }

  Future<void> rejectEmergencyRequest(String id, String reason) async {
    await updateEmergencyStatus(id, "REJECTED");
  }

  Future<Map<String, dynamic>> getRevenueStats() async {
    try {
      final response = await ApiService.dio.get("admin/revenue-stats/");
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await ApiService.dio.get("admin/users/");
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      return [
        {"username": "vipin_donor", "role": "DONOR", "donated": "₹45,000", "status": "Active"},
        {"username": "amit_hospital", "role": "HOSPITAL", "donated": "₹0", "status": "Active"},
        {"username": "jane_doe", "role": "DONOR", "donated": "₹1,20,000", "status": "Platinum"},
      ];
    }
  }

  Future<Map<String, dynamic>> getPlatformKPIs() async {
    try {
      final response = await ApiService.dio.get("admin/kpis/");
      return response.data;
    } catch (e) {
      return {
        "avg_funding_time": "4.2 Days",
        "verification_efficiency": "98.5%",
        "active_cases": 12,
        "total_donors": 1248,
      };
    }
  }

  Future<bool> allocatePoolFunds(String emergencyId, double amount) async {
    try {
      await ApiService.dio.post(
        "pool/allocate/",
        data: {
          "emergency_id": emergencyId,
          "amount": amount,
        },
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> broadcastNotification({required String title, required String message, String? role}) async {
    try {
      await ApiService.dio.post(
        "notifications/broadcast/",
        data: {
          "title": title,
          "message": message,
          if (role != null) "role": role,
        },
      );
      return true;
    } catch (e) {
      return false;
    }
  }
}
