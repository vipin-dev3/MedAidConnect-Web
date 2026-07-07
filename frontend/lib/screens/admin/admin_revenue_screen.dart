import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_service.dart';

class AdminRevenueScreen extends StatefulWidget {
  const AdminRevenueScreen({super.key});

  @override
  State<AdminRevenueScreen> createState() => _AdminRevenueScreenState();
}

class _AdminRevenueScreenState extends State<AdminRevenueScreen> {
  final AdminService _adminService = AdminService();
  late Future<Map<String, dynamic>> _revenueFuture;

  @override
  void initState() {
    super.initState();
    _revenueFuture = _adminService.getRevenueStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Revenue Analytics", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _revenueFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}", style: AppTextStyles.bodyMd));
          }

          final data = snapshot.data!;
          final dailyData = data['daily_data'] as List;
          final recentTransactions = data['recent_transactions'] as List;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroStats(data),
                const SizedBox(height: 32),
                _buildRevenueChart(dailyData),
                const SizedBox(height: 32),
                _buildSectionTitle("Transaction History"),
                const SizedBox(height: 16),
                _buildRecentTransactions(recentTransactions),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroStats(Map<String, dynamic> data) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final double revenue = double.tryParse(data['total_revenue']?.toString() ?? "0") ?? 0;
    final String trend = data['revenue_trend']?.toString() ?? "0%";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGold.withValues(alpha: 0.3),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Platform Lifetime Revenue",
            style: AppTextStyles.bodyMd.copyWith(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            currencyFormat.format(revenue),
            style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 40),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  "$trend vs last month",
                  style: AppTextStyles.bodySm.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().scale(duration: const Duration(milliseconds: 400), curve: Curves.easeOutBack);
  }

  Widget _buildRevenueChart(List dailyData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Daily Income Stream", style: AppTextStyles.h3),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                isVisible: true,
                majorGridLines: const MajorGridLines(width: 0),
              ),
              primaryYAxis: NumericAxis(isVisible: false),
              plotAreaBorderWidth: 0,
              series: <CartesianSeries>[
                SplineAreaSeries<dynamic, String>(
                  dataSource: dailyData,
                  xValueMapper: (data, _) => data['day']?.toString() ?? "",
                  yValueMapper: (data, _) => double.tryParse(data['value']?.toString() ?? "0") ?? 0,
                  gradient: LinearGradient(
                    colors: [AppColors.primaryGold.withValues(alpha: 0.3), AppColors.primaryGold.withValues(alpha: 0.0)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderColor: AppColors.primaryGold,
                  borderWidth: 3,
                )
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200));
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildRecentTransactions(List transactions) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');

    return Column(
      children: transactions.map((t) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.background,
              child: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryGold, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t['user']?.toString() ?? "ANON", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                  Text("Total: ${currencyFormat.format(double.tryParse(t['amount']?.toString() ?? "0") ?? 0)}", style: AppTextStyles.bodySm),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text("+${currencyFormat.format(double.tryParse(t['tip']?.toString() ?? "0") ?? 0)}", style: AppTextStyles.bodyMd.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                Text(t['date']?.toString() ?? "", style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
              ],
            ),
          ],
        ),
      )).toList(),
    ).animate().fadeIn(delay: const Duration(milliseconds: 400));
  }
}
