import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import 'api_service.dart';
import 'auth_service.dart';
import 'dashboard_refresh_service.dart';

class DonationService {

  Future<Map<String, dynamic>> createOrder({

    required double amount,

    required String emergencyId,

  }) async {

    try {

      String? token =
      await AuthService.storage.read(
        key: "access",
      );

      debugPrint(
        "TOKEN => $token",
      );

      debugPrint(
        "EMERGENCY ID => $emergencyId",
      );

      Response response =
      await ApiService.dio.post(

        "/create-order/",

        data: {
          // Explicitly ensuring field names match CreateOrderSerializer
          "amount": amount,
          "emergency_id": emergencyId,
        },

        options: Options(
          headers: {
            "Authorization":
            "Bearer $token",
          },
        ),
      );

      debugPrint(
        "ORDER RESPONSE => ${response.data}",
      );

      return Map<String, dynamic>.from(
        response.data,
      );

    } on DioException catch (e) {

      debugPrint(
        "CREATE ORDER ERROR STATUS => ${e.response?.statusCode}",
      );

      debugPrint(
        "CREATE ORDER ERROR DATA => ${e.response?.data}",
      );

      rethrow;
    }
  }

  Future<void> verifyPayment({

    required String orderId,

    required String paymentId,

    required String signature,

  }) async {

    try {

      String? token =
      await AuthService.storage.read(
        key: "access",
      );

      Response response =
      await ApiService.dio.post(

        "/verify-payment/",

        data: {

          "razorpay_order_id":
          orderId,

          "razorpay_payment_id":
          paymentId,

          "razorpay_signature":
          signature,
        },

        options: Options(
          headers: {
            "Authorization":
            "Bearer $token",
          },
        ),
      );

      debugPrint(
        "VERIFY RESPONSE => ${response.data}",
      );

      // Trigger global refresh for all dashboard listeners
      DashboardRefreshService.notifyDonationSuccess();

    } on DioException catch (e) {

      debugPrint(
        "VERIFY ERROR STATUS => ${e.response?.statusCode}",
      );

      debugPrint(
        "VERIFY ERROR DATA => ${e.response?.data}",
      );

      rethrow;
    }
  }
}
