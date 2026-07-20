import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/donation_history_model.dart';
import '../../models/donor_stats_model.dart';
import '../../models/donor_badge_model.dart';
import '../../models/user_model.dart';
import '../../services/donor_dashboard_service.dart';
import '../../services/auth_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../core/widgets/gold_button.dart';
import '../main/main_navigation_screen.dart';
import 'feedback_screen.dart';
import 'donation_receipt_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DonorDashboardService service = DonorDashboardService();
  final AuthService authService = AuthService();
  
  UserModel? user;
  DonorStatsModel? stats;
  DonorBadgeModel? badge;
  List<DonationHistoryModel> history = [];
  
  bool loading = true;
  String activeTab = "All";

  @override
  void initState() {
    super.initState();
    loadProfileData();
    DashboardRefreshService.refreshNotifier.addListener(_onRefresh);
  }

  @override
  void dispose() {
    DashboardRefreshService.refreshNotifier.removeListener(_onRefresh);
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) loadProfileData();
  }

  Future<void> loadProfileData() async {
    try {
      final results = await Future.wait([
        authService.getProfile(),
        service.getStats(),
        service.getBadges(),
        service.getHistory(),
      ]);

      if (mounted) {
        setState(() {
          user = results[0] as UserModel;
          stats = results[1] as DonorStatsModel;
          badge = (results[2] as List<DonorBadgeModel>).first;
          history = results[3] as List<DonationHistoryModel>;
          loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading profile data: $e");
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: loading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1000),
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
                          _buildUserInfoCard(),
                          const SizedBox(height: 32),
                          _buildAnalyticsGrid(),
                          const SizedBox(height: 32),
                          Text("Impact History", style: AppTextStyles.h3),
                          _buildFilterTabs(),
                        ],
                      ),
                    ),
                  ),
                  _buildFilteredListSliver(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _buildLogoutButton(),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 40)),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      title: Text("My Impact", style: AppTextStyles.h2),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
          onPressed: () async {
            await authService.logout();
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildUserInfoCard() {
    final String currentBadge = badge?.badge ?? "Bronze";
    Color badgeColor = AppColors.primaryGold;
    if (currentBadge == "Platinum") badgeColor = const Color(0xFFE5E4E2);
    if (currentBadge == "Silver") badgeColor = const Color(0xFFC0C0C0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.primaryGold.withOpacity(0.1),
            child: Text(
              user?.username.substring(0, 1).toUpperCase() ?? "D",
              style: AppTextStyles.h1.copyWith(color: AppColors.primaryGold),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.username ?? "Donor", style: AppTextStyles.h3),
                Text(user?.email ?? "Together we save lives", 
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, color: badgeColor, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        "$currentBadge Rank",
                        style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 10, end: 0);
  }

  Widget _buildAnalyticsGrid() {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Contribution Analytics", style: AppTextStyles.h3),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _analyticCard(
                "Total Donated",
                fmt.format(stats?.totalDonated ?? 0),
                Icons.account_balance_wallet_rounded,
                AppColors.primaryGold,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _analyticCard(
                "Lives Impacted",
                stats?.patientsSupported.toString() ?? "0",
                Icons.favorite_rounded,
                AppColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _analyticCard(
                "Pool Impact",
                fmt.format(stats?.poolDonations ?? 0),
                Icons.waves_rounded,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _analyticCard(
                "Direct Cases",
                fmt.format(stats?.emergencyDonations ?? 0),
                Icons.volunteer_activism_rounded,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        GoldButton(
          title: "View Blockchain Ledger",
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => MainNavigationScreen()),
              (route) => false,
            );
          },
        ),
        const SizedBox(height: 32),
        _buildFeedbackTile(),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _analyticCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(value, style: AppTextStyles.h3),
          Text(title, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildFeedbackTile() {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen())),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryGold.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.feedback_rounded, color: AppColors.primaryGold, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Help us Improve", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                  Text("Share your suggestions or report issues", style: AppTextStyles.bodySm),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ["All", "Successful", "Pending", "Failed"];
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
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
                border: Border.all(color: isSelected ? AppColors.primaryGold : Colors.black.withOpacity(0.05)),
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

  Widget _buildFilteredListSliver() {
    final List<DonationHistoryModel> filteredList = history.where((donation) {
      if (activeTab == "All") return true;
      if (activeTab == "Successful") return donation.paymentStatus.toUpperCase() == "SUCCESS";
      if (activeTab == "Pending") return donation.paymentStatus.toUpperCase() == "PENDING";
      if (activeTab == "Failed") {
        final s = donation.paymentStatus.toUpperCase();
        return s == "FAILED" || s == "CANCELLED";
      }
      return true;
    }).toList();

    if (filteredList.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_rounded, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
              const SizedBox(height: 16),
              Text("No $activeTab transactions found", 
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildHistoryCard(filteredList[index], index),
          childCount: filteredList.length,
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return InkWell(
      onTap: () async {
        await authService.logout();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.danger.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, color: AppColors.danger, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Exit Profile", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold, color: AppColors.danger)),
                  Text("Sign out of your donor account securely", style: AppTextStyles.bodySm.copyWith(color: AppColors.danger.withOpacity(0.7))),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.danger.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(DonationHistoryModel item, int index) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final date = DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt.toLocal());

    return InkWell(
      onTap: item.paymentStatus.toUpperCase() == "SUCCESS" 
        ? () => Navigator.push(
            context, 
            MaterialPageRoute(
              builder: (_) => DonationReceiptScreen(donation: item, user: user)
            )
          )
        : null,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black.withOpacity(0.03)),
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
                    Row(
                      children: [
                        Text(item.hospital, style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: (item.type == "POOL" ? Colors.blue : AppColors.primaryGold).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.type,
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: item.type == "POOL" ? Colors.blue : AppColors.primaryGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(fmt.format(item.amount), style: AppTextStyles.h3.copyWith(color: AppColors.darkGold)),
                    if (item.paymentStatus.toUpperCase() == "SUCCESS")
                      Text("View Receipt", style: TextStyle(fontSize: 9, color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
                  ],
                ),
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
            if (item.blockchainHash != null && item.blockchainHash!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.link_rounded, size: 12, color: AppColors.primaryGold),
                    const SizedBox(width: 6),
                    Text(
                      "TX: ${item.blockchainHash!.contains("error") ? "0xsim_${item.id.substring(0,6)}" : item.blockchainHash!.substring(0, 10)}...",
                      style: GoogleFonts.sourceCodePro(fontSize: 10, color: AppColors.primaryGold, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.blockchainHash!.contains("sim") || item.blockchainHash!.contains("error") ? "OFFLINE VERIFIED" : "IMMUTABLE",
                      style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: item.blockchainHash!.contains("sim") || item.blockchainHash!.contains("error") ? AppColors.warning : AppColors.success, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveX(begin: 10, end: 0);
  }

  Widget _statusBadge(String status) {
    Color color = AppColors.success;
    final s = status.toUpperCase();
    if (s == "PENDING") color = AppColors.warning;
    if (s == "FAILED" || s == "CANCELLED") color = AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        s,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
