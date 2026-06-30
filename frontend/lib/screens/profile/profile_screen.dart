import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/donation_history_model.dart';
import '../../services/donor_dashboard_service.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DonorDashboardService service = DonorDashboardService();
  List<DonationHistoryModel> history = [];
  bool loading = true;
  String activeTab = "All";

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final data = await service.getHistory();
      if (mounted) setState(() { history = data; loading = false; });
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Impact History", style: AppTextStyles.h3),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            onPressed: () async {
              await AuthService().logout();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
      ),
      body: loading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : Column(
            children: [
              _buildFilterTabs(),
              Expanded(
                child: _buildFilteredList(),
              ),
            ],
          ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ["All", "Successful", "Pending", "Failed"];
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isSelected = activeTab == tabs[index];
          return GestureDetector(
            onTap: () => setState(() => activeTab = tabs[index]),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryGold : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? AppColors.primaryGold : Colors.black.withValues(alpha: 0.05)),
              ),
              child: Center(
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilteredList() {
    final List<DonationHistoryModel> filteredList = history.where((donation) {
      if (activeTab == "All") return true;
      if (activeTab == "Successful") return donation.paymentStatus.toUpperCase() == "SUCCESS";
      if (activeTab == "Pending") return donation.paymentStatus.toUpperCase() == "PENDING";
      if (activeTab == "Failed") return donation.paymentStatus.toUpperCase() == "FAILED";
      return true;
    }).toList();

    if (filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text("No $activeTab transactions found", 
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: filteredList.length,
      itemBuilder: (context, index) => _buildHistoryCard(filteredList[index], index),
    );
  }

  Widget _buildHistoryCard(DonationHistoryModel item, int index) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final date = DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.patientName, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                  Text(item.hospital, style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold)),
                ],
              ),
              Text(fmt.format(item.amount), style: AppTextStyles.h3.copyWith(color: AppColors.darkGold)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
              _statusBadge(item.paymentStatus),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveX(begin: 10, end: 0);
  }

  Widget _statusBadge(String status) {
    Color color = AppColors.success;
    if (status.toUpperCase() == "PENDING") color = AppColors.warning;
    if (status.toUpperCase() == "FAILED") color = AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
