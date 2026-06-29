import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/user_model.dart';
import '../../models/donation_history_model.dart';
import '../../services/auth_service.dart';
import '../../services/donor_dashboard_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? user;
  List<DonationHistoryModel> history = [];
  bool loading = true;
  String activeTab = "All";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        AuthService().getProfile(),
        DonorDashboardService().getHistory(),
      ]);
      setState(() {
        user = results[0] as UserModel;
        history = results[1] as List<DonationHistoryModel>;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("My Donations", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            onPressed: () async {
              await AuthService().logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: loading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : Column(
            children: [
              _buildFilterTabs(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: history.length,
                  itemBuilder: (context, index) => _buildHistoryCard(history[index], index),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ["All", "Successful", "Pending", "Failed"];
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 8),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isSelected = activeTab == tabs[index];
          return GestureDetector(
            onTap: () => setState(() => activeTab = tabs[index]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryGold : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? AppColors.primaryGold : Colors.black.withOpacity(0.05)),
              ),
              child: Center(
                child: Text(
                  tabs[index],
                  style: AppTextStyles.bodySm.copyWith(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(DonationHistoryModel donation, int index) {
    final isSuccess = donation.paymentStatus.toUpperCase() == "SUCCESS";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "₹ ${NumberFormat('#,##,###').format(donation.amount)}",
                  style: AppTextStyles.h3,
                ),
                const SizedBox(height: 4),
                Text(
                  donation.patientName,
                  style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  DateFormat('dd MMM yyyy • hh:mm a').format(donation.createdAt),
                  style: AppTextStyles.bodySm,
                ),
                if (donation.blockchainHash != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.link_rounded, size: 14, color: AppColors.primaryGold),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "Tx: ${donation.blockchainHash}",
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.primaryGold,
                            fontSize: 10,
                            fontStyle: FontStyle.italic,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (isSuccess ? AppColors.success : AppColors.warning).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isSuccess ? "Successful" : donation.paymentStatus,
              style: AppTextStyles.bodySm.copyWith(
                color: isSuccess ? AppColors.success : AppColors.warning,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).moveX(begin: 20, end: 0);
  }
}
