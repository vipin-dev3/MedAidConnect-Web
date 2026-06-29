import 'package:dio/dio.dart';

import '../models/donor_stats_model.dart';
import '../models/donation_history_model.dart';
import '../models/monthly_donation_model.dart';
import '../models/donor_badge_model.dart';

import 'api_service.dart';
import 'auth_service.dart';

class DonorDashboardService {
  //-------------------------------------------------------
  // Authorization Header
  //-------------------------------------------------------

  Future<Options> _options() async {
    final token = await AuthService.storage.read(
      key: "access",
    );

    return Options(
      headers: {
        "Authorization": "Bearer $token",
      },
    );
  }

  //-------------------------------------------------------
  // Dashboard Statistics
  //-------------------------------------------------------

  Future<DonorStatsModel> getStats() async {
    final response = await ApiService.dio.get(
      "/donations/my-stats/",
      options: await _options(),
    );

    return DonorStatsModel.fromJson(response.data);
  }

  //-------------------------------------------------------
  // Donation History
  //-------------------------------------------------------

  Future<List<DonationHistoryModel>> getHistory() async {
    final response = await ApiService.dio.get(
      "/donations/my-history/",
      options: await _options(),
    );

    return (response.data as List)
        .map((e) => DonationHistoryModel.fromJson(e))
        .toList();
  }

  //-------------------------------------------------------
  // Monthly Donations
  //-------------------------------------------------------

  Future<List<MonthlyDonationModel>> getMonthlyChart() async {
    final response = await ApiService.dio.get(
      "/donations/monthly-chart/",
      options: await _options(),
    );

    return (response.data as List)
        .map((e) => MonthlyDonationModel.fromJson(e))
        .toList();
  }

  //-------------------------------------------------------
  // Donor Badge
  //-------------------------------------------------------

  Future<List<DonorBadgeModel>> getBadges() async {
    final response = await ApiService.dio.get(
      "/donations/badges/",
      options: await _options(),
    );

    return [
      DonorBadgeModel.fromJson(response.data),
    ];
  }

  Future<Map<String, dynamic>> getPoolStatus() async {
    try {
      final response = await ApiService.dio.get(
        "/pool/status/",
        options: await _options(),
      );
      return response.data;
    } catch (e) {
      return {
        "current_balance": 0.0,
        "fill_percentage": 0.0,
        "max_capacity": 2000000.0,
      };
    }
  }
}

