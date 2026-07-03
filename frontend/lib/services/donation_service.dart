import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'dashboard_refresh_service.dart';

class DonationService {
  Future<Map<String, dynamic>> createOrder({required double amount, String? emergencyId}) async {
    try {
      String? token = await AuthService.storage.read(key: "access");
      Map<String, dynamic> data = {"amount": amount};
      if (emergencyId != null && emergencyId.isNotEmpty) data["emergency_id"] = emergencyId;
      Response response = await ApiService.dio.post("/create-order/", data: data, options: Options(headers: {"Authorization": "Bearer $token"}));
      return Map<String, dynamic>.from(response.data);
    } catch (e) { rethrow; }
  }

  Future<void> verifyPayment({required String orderId, required String paymentId, required String signature, required double amount, String? emergencyId}) async {
    try {
      String? token = await AuthService.storage.read(key: "access");
      await ApiService.dio.post("/verify-payment/", data: {"razorpay_order_id": orderId, "razorpay_payment_id": paymentId, "razorpay_signature": signature, "amount": amount, "emergency_id": emergencyId}, options: Options(headers: {"Authorization": "Bearer $token"}));
      DashboardRefreshService.notifyDonationSuccess();
    } catch (e) { rethrow; }
  }
}
