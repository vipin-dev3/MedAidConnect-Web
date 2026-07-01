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

      print(
        "TOKEN => $token",
      );

      print(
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

      print(
        "ORDER RESPONSE => ${response.data}",
      );

      return Map<String, dynamic>.from(
        response.data,
      );

    } on DioException catch (e) {

      print(
        "CREATE ORDER ERROR STATUS => ${e.response?.statusCode}",
      );

      print(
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

      print(
        "VERIFY RESPONSE => ${response.data}",
      );

      // Trigger global refresh for all dashboard listeners
      DashboardRefreshService.notifyDonationSuccess();

    } on DioException catch (e) {

      print(
        "VERIFY ERROR STATUS => ${e.response?.statusCode}",
      );

      print(
        "VERIFY ERROR DATA => ${e.response?.data}",
      );

      rethrow;
    }
  }
}
