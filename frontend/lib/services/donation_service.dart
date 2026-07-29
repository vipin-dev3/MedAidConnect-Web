import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'api_service.dart';
import 'dashboard_refresh_service.dart';
import 'payment_persistence_service.dart';
import '../models/donation_history_model.dart';

class DonationService {
  final PaymentPersistenceService _persistence = PaymentPersistenceService();

  Future<Map<String, dynamic>> createOrder({required double amount, String? emergencyId}) async {
    try {
      Map<String, dynamic> data = {"amount": amount};
      if (emergencyId != null && emergencyId.isNotEmpty) data["emergency_id"] = emergencyId;
      Response response = await ApiService.dio.post("create-order/", data: data);
      return Map<String, dynamic>.from(response.data);
    } catch (e) { rethrow; }
  }

  Future<DonationHistoryModel> verifyPayment({required String orderId, required String paymentId, required String signature, required double amount, String? emergencyId}) async {
    final Map<String, dynamic> verificationData = {
      "orderId": orderId,
      "paymentId": paymentId,
      "signature": signature,
      "amount": amount,
      "emergencyId": emergencyId
    };

    try {
      final response = await ApiService.dio.post("verify-payment/", 
        data: {
          "razorpay_order_id": orderId, 
          "razorpay_payment_id": paymentId, 
          "razorpay_signature": signature, 
          "amount": amount, 
          "emergency_id": emergencyId
        }, 
      );
      
      if (response.data["status"] == "Already Verified") {
        debugPrint("Transaction already verified on server.");
      }

      DashboardRefreshService.notifyDonationSuccess();
      await _persistence.removeVerification(paymentId);

      return DonationHistoryModel.fromJson(response.data["donation"]);
    } catch (e) { 
      if (e is DioException && (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.connectionError)) {
        await _persistence.savePendingVerification(verificationData);
      }
      rethrow; 
    }
  }

  Future<void> retryPendingVerifications() async {
    final list = await _persistence.getPendingVerifications();
    if (list.isEmpty) return;

    debugPrint("Retrying ${list.length} pending verifications...");
    for (var data in list) {
      try {
        await verifyPayment(
          orderId: data['orderId'],
          paymentId: data['paymentId'],
          signature: data['signature'],
          amount: data['amount'],
          emergencyId: data['emergencyId']
        );
      } catch (e) {
        debugPrint("Retry failed for ${data['paymentId']}: $e");
      }
    }
  }

  Future<void> paymentFailed({required String orderId, String? paymentId, required String reason, String status = "FAILED"}) async {
    try {
      await ApiService.dio.post("payment-failed/", 
        data: {
          "order_id": orderId, 
          "payment_id": paymentId, 
          "reason": reason, 
          "status": status
        }, 
      );
    } catch (e) {
      debugPrint("Failed to record payment failure: $e");
    }
  }
}
