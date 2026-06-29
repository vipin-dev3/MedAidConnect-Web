import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/quick_action_card.dart';
import '../../services/auth_service.dart';
import '../../services/donor_dashboard_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../models/donor_stats_model.dart';
import '../../models/donation_history_model.dart';
import '../../models/user_model.dart';
import '../main/notification_screen.dart';

class DonorDashboardScreen extends StatefulWidget {
  const DonorDashboardScreen({super.key});

  @override
  State<DonorDashboardScreen> createState() => _DonorDashboardScreenState();
}

class _DonorDashboardScreenState extends State<DonorDashboardScreen> {
  final DonorDashboardService service = DonorDashboardService();
  late Future<void> dashboardData;
  DonorStatsModel? stats;
  UserModel? user;
  Map<String, dynamic>? poolStats;
  List<DonationHistoryModel> history = [];

  @override
  void initState() {
    super.initState();
    dashboardData = loadAllData();
    DashboardRefreshService.refreshNotifier.addListener(_onRefresh);
  }

  @override
  void dispose() {
    DashboardRefreshService.refreshNotifier.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) setState(() => dashboardData = loadAllData());
  }

  Future<void> loadAllData() async {
    try {
      final results = await Future.wait([
        AuthService().getProfile(),
        service.getStats(),
        service.getHistory(),
        service.getPoolStatus(),
      ]);
      user = results[0] as UserModel;
      stats = results[1] as DonorStatsModel;
      history = results[2] as List<DonationHistoryModel>;
      poolStats = results[3] as Map<String, dynamic>;
    } catch (e) {
      debugPrint("Dashboard error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder(
        future: dashboardData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && user == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }

          return RefreshIndicator(
            onRefresh: () async => _onRefresh(),
            color: AppColors.primaryGold,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        _buildHeroBalanceCard(),
                        const SizedBox(height: 32),
                        _buildQuickActionsGrid(),
                        const SizedBox(height: 32),
                        _buildSectionHeader("Active Emergencies", "View All"),
                        const SizedBox(height: 16),
                        _buildActiveEmergenciesList(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              "Hello, ${user?.username ?? 'Donor'}",
                              style: AppTextStyles.h2,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text("👋", style: TextStyle(fontSize: 24)),
                        ],
                      ),
                      Text("Every donation makes a difference", style: AppTextStyles.bodySm),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBalanceCard() {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final balance = double.tryParse(poolStats?['current_balance']?.toString() ?? '0') ?? 0;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "Emergency Pool Balance",
                  style: AppTextStyles.bodyMd.copyWith(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.info_outline_rounded, color: Colors.white70, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              currencyFormat.format(balance),
              style: GoogleFonts.poppins(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.trending_up, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          "+${poolStats?['fill_percentage'] ?? 0}% capacity",
                          style: AppTextStyles.bodySm.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 28),
            ],
          ),
        ],
      ),
    ).animate().scale(duration: const Duration(milliseconds: 400), curve: Curves.easeOutBack);
  }

  Widget _buildQuickActionsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Quick Actions", style: AppTextStyles.h3),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: [
            QuickActionCard(title: "Donate", icon: Icons.favorite_rounded, onTap: () {}),
            QuickActionCard(title: "Emergencies", icon: Icons.local_hospital_rounded, onTap: () {}),
            QuickActionCard(title: "Transparency", icon: Icons.shield_rounded, onTap: () {}),
            QuickActionCard(title: "My Donations", icon: Icons.history_rounded, onTap: () {}),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.h3),
        TextButton(
          onPressed: () {},
          child: Text(action, style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildActiveEmergenciesList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.car_crash_rounded, color: AppColors.primaryGold, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Accident Case - Delhi", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                    Text("Funds Needed", style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              _buildVerifiedBadge(),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹ 80,000", style: AppTextStyles.h3.copyWith(color: AppColors.darkGold)),
              Text("65%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.65,
              minHeight: 8,
              backgroundColor: Color(0xFFF3F4F6),
              valueColor: AlwaysStoppedAnimation(AppColors.primaryGold),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200)).moveY(begin: 10, end: 0);
  }

  Widget _buildVerifiedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 12),
          const SizedBox(width: 4),
          Text("AI Verified", style: AppTextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 10)),
        ],
      ),
    );
  }
}
