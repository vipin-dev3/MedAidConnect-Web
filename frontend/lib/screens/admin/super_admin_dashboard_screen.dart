import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/premium_stat_card.dart';
import '../../core/widgets/quick_action_card.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../models/emergency_model.dart';
import '../profile/profile_screen.dart';
import 'admin_ocr_review_screen.dart';
import 'platform_logs_screen.dart';
import 'admin_revenue_screen.dart';
import 'manage_hospitals_screen.dart';
import 'manage_users_screen.dart';
import 'platform_kpi_dashboard.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  final AdminService adminService = AdminService();
  late Future<void> dashboardData;
  UserModel? user;
  Map<String, dynamic>? stats;
  List<EmergencyModel> pendingEmergencies = [];

  @override
  void initState() {
    super.initState();
    dashboardData = loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final results = await Future.wait([
        AuthService().getProfile(),
        adminService.getPlatformStats(),
        adminService.getAllEmergencies(),
      ]);

      setState(() {
        user = results[0] as UserModel;
        stats = results[1] as Map<String, dynamic>;
        final allEmergencies = results[2] as List<EmergencyModel>;
        pendingEmergencies = allEmergencies.where((e) => e.status == 'PENDING').toList();
      });
    } catch (e) {
      debugPrint("Admin Dashboard Error: $e");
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
            onRefresh: () async {
              setState(() => dashboardData = loadDashboard());
              await dashboardData;
            },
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
                        _buildHeroCard(),
                        const SizedBox(height: 32),
                        _buildStatsGrid(),
                        const SizedBox(height: 32),
                        _buildQuickActions(),
                        const SizedBox(height: 32),
                        _buildSectionHeader("Pending Approvals", "View All"),
                        const SizedBox(height: 16),
                        _buildPendingList(),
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
        background: Padding(
          padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Super Admin", style: AppTextStyles.label.copyWith(color: AppColors.primaryGold, fontSize: 10)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text("Hello, ${user?.username ?? 'Admin'}", style: AppTextStyles.h2),
                      const SizedBox(width: 8),
                      const Text("👑", style: TextStyle(fontSize: 24)),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryGold, width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.admin_panel_settings_outlined, color: AppColors.primaryGold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "Total Platform Funds",
                  style: AppTextStyles.bodyMd.copyWith(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.account_balance_rounded, color: Colors.white70, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              currencyFormat.format(stats?['pool_balance'] ?? 0),
              style: GoogleFonts.poppins(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "System Status: Online",
              style: AppTextStyles.bodySm.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(
          child: PremiumStatCard(
            title: "Total Hospitals",
            value: "${stats?['total_hospitals'] ?? 0}",
            icon: Icons.local_hospital_rounded,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: PremiumStatCard(
            title: "Pending Cases",
            value: "${stats?['pending_emergencies'] ?? 0}",
            icon: Icons.pending_actions_rounded,
            color: Colors.orangeAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Management Console", style: AppTextStyles.h3),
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
              title: "Revenue",
              icon: Icons.monetization_on_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminRevenueScreen())),
            ),
            QuickActionCard(
              title: "Hospitals",
              icon: Icons.local_hospital_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageHospitalsScreen())),
            ),
            QuickActionCard(
              title: "Users",
              icon: Icons.people_alt_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen())),
            ),
            QuickActionCard(
              title: "KPIs",
              icon: Icons.analytics_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlatformKPIDashboard())),
            ),
            QuickActionCard(
              title: "Audit Logs",
              icon: Icons.history_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlatformLogsScreen())),
            ),
            QuickActionCard(
              title: "Settings",
              icon: Icons.settings_rounded,
              onTap: () {},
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
        TextButton(
          onPressed: () {},
          child: Text(action, style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildPendingList() {
    if (pendingEmergencies.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: AppColors.success.withValues(alpha: 0.5), size: 48),
            const SizedBox(height: 16),
            Text("All cases processed", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return Column(
      children: pendingEmergencies.take(3).map((e) => _buildPendingItem(e)).toList(),
    );
  }

  Widget _buildPendingItem(EmergencyModel e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.person_outline_rounded, color: AppColors.primaryGold, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.patientName, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                Text(e.disease, style: AppTextStyles.bodySm),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final refresh = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminOCRReviewScreen(emergency: e),
                ),
              );
              if (refresh == true) {
                setState(() => dashboardData = loadDashboard());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGold,
              minimumSize: const Size(80, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text("Review", style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).moveY(begin: 10, end: 0);
  }
}
