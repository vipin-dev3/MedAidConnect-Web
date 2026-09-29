import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/hover_card.dart';
import '../../services/auth_service.dart';
import '../../services/donor_dashboard_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../models/donor_stats_model.dart';
import '../../models/donation_history_model.dart';
import '../../models/donor_badge_model.dart';
import '../../models/user_model.dart';
import '../../models/emergency_model.dart';
import '../../services/emergency_service.dart';
import '../emergency/emergency_list_screen.dart';
import '../welcome/pooled_fund_screen.dart';
import '../profile/profile_screen.dart';
import '../main/notification_screen.dart';
import '../../services/notification_service.dart';
import '../../widgets/donor/impact_card.dart';
import '../donation/general_pool_donation_screen.dart';
import '../../services/donation_service.dart';
import 'leaderboard_screen.dart';

class DonorDashboardScreen extends StatefulWidget {
  const DonorDashboardScreen({super.key});

  @override
  State<DonorDashboardScreen> createState() => _DonorDashboardScreenState();
}

class _DonorDashboardScreenState extends State<DonorDashboardScreen> {
  final DonorDashboardService service = DonorDashboardService();
  final DonationService _donationService = DonationService();
  late Future<void> dashboardData;
  
  DonorStatsModel? stats;
  UserModel? user;
  List<DonationHistoryModel> history = [];
  List<EmergencyModel> activeEmergencies = [];
  DonorBadgeModel? badge;
  bool hasUnreadNotifications = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    dashboardData = loadAllData();
    _donationService.retryPendingVerifications();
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
      if (mounted) setState(() => _hasError = false);
      
      final results = await Future.wait([
        AuthService().getProfile(),
        service.getStats(),
        service.getHistory(),
        EmergencyService().getEmergencies(),
        service.getBadges(),
      ]);
      
      final historyRes = await service.getHistory();
      final emergencies = await EmergencyService().getEmergencies();
      final badges = await service.getBadges();
      final notifications = await NotificationService().getNotifications();
      
      if (mounted) {
        setState(() {
          user = results[0] as UserModel;
          stats = results[1] as DonorStatsModel;
          history = historyRes;
          activeEmergencies = emergencies.take(3).toList();
          badge = badges.first;
          hasUnreadNotifications = notifications.any((n) => !n.isRead);
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint("Dashboard error: $e");
      if (mounted) setState(() => _hasError = true);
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

          if (_hasError && user == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    const Text("Session Expired or Connection Error", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text("Please check your internet or log in again.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),
                    ElevatedButton(onPressed: _onRefresh, child: const Text("Retry")),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _onRefresh(),
            color: AppColors.primaryGold,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          ImpactCard(
                            totalDonated: stats?.totalDonated ?? 0,
                            poolDonated: stats?.poolDonations ?? 0,
                            emergencyDirect: stats?.emergencyDonations ?? 0,
                            livesSaved: stats?.patientsSupported ?? 0,
                          ).animate().fadeIn(duration: const Duration(milliseconds: 400)).moveY(begin: 10, end: 0),
                          const SizedBox(height: 32),
                          _buildBadgeAndStreakRow().animate().fadeIn(delay: const Duration(milliseconds: 200)).moveY(begin: 10, end: 0),
                          const SizedBox(height: 40),
                          Text("Quick Actions", style: AppTextStyles.h3),
                          const SizedBox(height: 24),
                          _buildQuickActionsGrid(),
                          const SizedBox(height: 40),
                        ],
                      ),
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
                      Text("Hello, ${user?.username ?? 'Donor'}", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text("Every donation makes a difference", style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 28),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationScreen()),
                      ).then((_) => _onRefresh()),
                    ),
                    if (hasUnreadNotifications)
                      Positioned(
                        right: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeAndStreakRow() {
    final String currentBadge = badge?.badge ?? "Bronze";
    final int streakDays = badge?.streak ?? 0;
    
    return Row(
      children: [
        Expanded(
          child: _achievementCard(
            "Donor Rank", 
            currentBadge, 
            Icons.emoji_events_rounded, 
            const Color(0xFFCD7F32)
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _achievementCard(
            "Impact Streak", 
            "$streakDays Days",
            Icons.local_fire_department_rounded, 
            Colors.orange
          ),
        ),
      ],
    );
  }

  Widget _achievementCard(String title, String value, IconData icon, Color color) {
    return HoverCard(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
              Text(value, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    final actions = [
      (
        title: "Support Pool",
        icon: Icons.shield_rounded,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GeneralPoolDonationScreen())),
      ),
      (
        title: "Leaderboard",
        icon: Icons.emoji_events_rounded,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
      ),
      (
        title: "Emergencies",
        icon: Icons.add_box_rounded,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyListScreen())),
      ),
      (
        title: "Profile",
        icon: Icons.person_rounded,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 720
            ? 4
            : (constraints.maxWidth >= 480 ? 3 : 2);
        final childAspectRatio = constraints.maxWidth >= 720 ? 1.15 : 1.1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _quickAction(
              action.title,
              action.icon,
              action.onTap,
            ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).moveY(begin: 12, end: 0);
          },
        );
      },
    );
  }

  Widget _quickAction(String title, IconData icon, VoidCallback onTap) {
    return HoverCard(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryGold, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
