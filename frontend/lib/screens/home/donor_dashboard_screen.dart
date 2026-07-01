import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/quick_action_card.dart';
import '../../services/auth_service.dart';
import '../../services/donor_dashboard_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../models/donor_stats_model.dart';
import '../../models/donation_history_model.dart';
import '../../models/monthly_donation_model.dart';
import '../../models/donor_badge_model.dart';
import '../../models/user_model.dart';
import '../../models/emergency_model.dart';
import '../../services/emergency_service.dart';
import '../emergency/emergency_list_screen.dart';
import '../welcome/pooled_fund_screen.dart';
import '../profile/profile_screen.dart';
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
  List<EmergencyModel> activeEmergencies = [];
  List<MonthlyDonationModel> monthlyData = [];
  DonorBadgeModel? badge;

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
        EmergencyService().getEmergencies(),
        service.getMonthlyChart(),
        service.getBadges(),
      ]);
      
      if (mounted) {
        setState(() {
          user = results[0] as UserModel;
          stats = results[1] as DonorStatsModel;
          history = results[2] as List<DonationHistoryModel>;
          poolStats = results[3] as Map<String, dynamic>;
          activeEmergencies = (results[4] as List<EmergencyModel>).take(3).toList();
          monthlyData = results[5] as List<MonthlyDonationModel>;
          badge = (results[6] as List<DonorBadgeModel>).first;
        });
      }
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
                        _buildHeroImpactCard(),
                        const SizedBox(height: 32),
                        _buildBadgeAndStreakRow(),
                        const SizedBox(height: 32),
                        _buildQuickActionsGrid(),
                        const SizedBox(height: 32),
                        _buildSectionHeader("Monthly Giving Impact", ""),
                        const SizedBox(height: 16),
                        _buildImpactChart(),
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
      expandedHeight: 120,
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
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Hello, ${user?.username ?? 'Donor'}", style: AppTextStyles.h2),
                      Text("Every donation makes a difference", style: AppTextStyles.bodySm),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImpactCard() {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final total = stats?.totalDonated ?? 0;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: AppColors.primaryGold.withValues(alpha: 0.3), blurRadius: 25, offset: const Offset(0, 12))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Lifetime Contribution", style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(fmt.format(total), style: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 20),
          Row(
            children: [
              _impactStat("Lives Saved", stats?.patientsSupported.toString() ?? "0"),
              const SizedBox(width: 24),
              _impactStat("Hospitals", stats?.hospitalsSupported.toString() ?? "0"),
            ],
          ),
        ],
      ),
    ).animate().scale(curve: Curves.easeOutBack);
  }

  Widget _impactStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildBadgeAndStreakRow() {
    final String currentBadge = badge?.badge ?? "Bronze";
    Color badgeColor = AppColors.primaryGold;
    if (currentBadge == "Platinum") badgeColor = const Color(0xFFE5E4E2);
    if (currentBadge == "Silver") badgeColor = const Color(0xFFC0C0C0);

    return Row(
      children: [
        Expanded(
          child: _achievementCard(
            "Donor Rank", 
            currentBadge, 
            Icons.verified_rounded, 
            badgeColor
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _achievementCard(
            "Impact Streak", 
            "${history.length} Days", 
            Icons.local_fire_department_rounded, 
            Colors.orange
          ),
        ),
      ],
    );
  }

  Widget _achievementCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactChart() {
    if (monthlyData.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: monthlyData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.amount)).toList(),
              isCurved: true,
              color: AppColors.primaryGold,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: AppColors.primaryGold.withValues(alpha: 0.1)),
            ),
          ],
        ),
      ),
    );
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
            QuickActionCard(
              title: "Donate",
              icon: Icons.favorite_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyListScreen())),
            ),
            QuickActionCard(
              title: "Emergencies",
              icon: Icons.local_hospital_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyListScreen())),
            ),
            QuickActionCard(
              title: "Transparency",
              icon: Icons.shield_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PooledFundScreen(showContinueButton: false))),
            ),
            QuickActionCard(
              title: "My Profile",
              icon: Icons.person_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            ),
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
        if (action.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyListScreen())),
            child: Text(action, style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }

  Widget _buildActiveEmergenciesList() {
    if (activeEmergencies.isEmpty) return const Center(child: Text("No active cases"));
    return Column(
      children: activeEmergencies.map((e) => _buildEmergencyListItem(e)).toList(),
    );
  }

  Widget _buildEmergencyListItem(EmergencyModel e) {
    final needed = double.tryParse(e.amountNeeded) ?? 0;
    final raised = double.tryParse(e.amountRaised) ?? 0;
    final progress = needed == 0 ? 0.0 : (raised / needed).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.emergency_rounded, color: AppColors.primaryGold, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.disease, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                    Text(e.patientName, style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              _buildVerifiedBadge(e),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹ ${NumberFormat('#,##,###').format(needed)}", style: AppTextStyles.h3.copyWith(color: AppColors.darkGold)),
              Text("${(progress * 100).toInt()}%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFF3F4F6),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedBadge(EmergencyModel e) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(e.isAiVerified ? "AI Verified" : "Pending", style: const TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.bold)),
    );
  }
}
