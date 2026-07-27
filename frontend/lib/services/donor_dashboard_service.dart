import '../models/donor_stats_model.dart';
import '../models/donation_history_model.dart';
import '../models/monthly_donation_model.dart';
import '../models/donor_badge_model.dart';
import 'api_service.dart';

class DonorDashboardService {
  Future<DonorStatsModel> getStats() async {
    final response = await ApiService.dio.get("/donations/my-stats/");
    return DonorStatsModel.fromJson(response.data);
  }

  Future<List<DonationHistoryModel>> getHistory() async {
    final response = await ApiService.dio.get("/donations/my-history/");
    return (response.data as List).map((e) => DonationHistoryModel.fromJson(e)).toList();
  }

  Future<List<MonthlyDonationModel>> getMonthlyChart() async {
    final response = await ApiService.dio.get("/donations/monthly-chart/");
    return (response.data as List).map((e) => MonthlyDonationModel.fromJson(e)).toList();
  }

  Future<List<DonorBadgeModel>> getBadges() async {
    final response = await ApiService.dio.get("/donations/badges/");
    return [DonorBadgeModel.fromJson(response.data)];
  }

  Future<List<dynamic>> getLeaderboard() async {
    try {
      final response = await ApiService.dio.get("/donations/leaderboard/");
      return response.data as List;
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getPoolStatus() async {
    try {
      final response = await ApiService.dio.get("/pool/status/");
      return response.data;
    } catch (e) {
      return {"current_balance": 0.0, "fill_percentage": 0.0, "max_capacity": 2000000.0};
    }
  }

  Future<Map<String, dynamic>> getTransparencyStats() async {
    final response = await ApiService.dio.get("/transparency/stats/");
    return response.data;
  }

  Future<List<dynamic>> getBlockchainLogs() async {
    try {
      final response = await ApiService.dio.get("/blockchain/logs/");
      return response.data as List;
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getBlockchainPoolGrowth({String range = "Week"}) async {
    try {
      final response = await ApiService.dio.get(
        "/blockchain/pool-growth/", 
        queryParameters: {"range": range},
      );
      return response.data as List;
    } catch (e) {
      return [];
    }
  }
}
