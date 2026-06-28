import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/premium_stat_card.dart';
import '../../core/widgets/quick_action_card.dart';
import '../../services/auth_service.dart';
import '../../services/hospital_service.dart';
import '../../models/emergency_model.dart';
import '../../models/user_model.dart';
import '../profile/profile_screen.dart';
import 'create_emergency_screen.dart';
import 'upload_reports_screen.dart';
import 'hospital_ocr_history_screen.dart';
import 'hospital_profile_screen.dart';

class HospitalDashboardScreen extends StatefulWidget {
  const HospitalDashboardScreen({super.key});

  @override
  State<HospitalDashboardScreen> createState() => _HospitalDashboardScreenState();
}

class _HospitalDashboardScreenState extends State<HospitalDashboardScreen> {
  final HospitalService hospitalService = HospitalService();
  late Future<void> dashboardData;
  UserModel? user;
  Map<String, dynamic>? stats;
  List<EmergencyModel> myEmergencies = [];

  @override
  void initState() {
    super.initState();
    dashboardData = loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final results = await Future.wait([
        AuthService().getProfile(),
        hospitalService.getHospitalDashboardStats(),
        hospitalService.getHospitalEmergencies(),
      ]);
      setState(() {
        user = results[0] as UserModel;
        stats = results[1] as Map<String, dynamic>;
        myEmergencies = results[2] as List<EmergencyModel>;
      });
    } catch (e) {
      debugPrint("Hospital Dashboard Error: $e");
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
                        _buildStatsRow(),
                        const SizedBox(height: 32),
                        _buildQuickActions(),
                        const SizedBox(height: 32),
                        _buildSectionHeader("Hospital Cases", "View All"),
                        const SizedBox(height: 16),
                        _buildCasesList(),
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
                      Text("Hospital Admin", style: AppTextStyles.bodySm),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              "Hello, ${user?.username ?? 'Admin'}",
                              style: AppTextStyles.h2,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text("🏥", style: TextStyle(fontSize: 24)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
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
                      child: Icon(Icons.person_outline_rounded, color: AppColors.primaryGold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    return Row(
      children: [
        Expanded(
          child: PremiumStatCard(
            title: "Active Cases",
            value: "${stats?['active_cases'] ?? 0}",
            icon: Icons.emergency_rounded,
            color: Colors.redAccent,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: PremiumStatCard(
            title: "Total Raised",
            value: currencyFormat.format(stats?['total_raised'] ?? 0),
            icon: Icons.account_balance_wallet_rounded,
            trend: "+8.2%",
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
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
              title: "Create Request",
              icon: Icons.add_circle_outline_rounded,
              onTap: () async {
                final refresh = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateEmergencyScreen()),
                );
                if (refresh == true) {
                  setState(() => dashboardData = loadDashboard());
                }
              },
            ),
            QuickActionCard(
              title: "Upload Reports",
              icon: Icons.upload_file_rounded,
              onTap: () async {
                final refresh = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UploadReportsScreen()),
                );
                if (refresh == true) {
                  setState(() => dashboardData = loadDashboard());
                }
              },
            ),
            QuickActionCard(
              title: "OCR Results",
              icon: Icons.document_scanner_rounded,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HospitalOCRHistoryScreen()),
                );
              },
            ),
            QuickActionCard(
              title: "Hospital Profile",
              icon: Icons.local_hospital_rounded,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HospitalProfileScreen()),
                );
              },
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

  Widget _buildCasesList() {
    if (myEmergencies.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            Icon(Icons.assignment_late_outlined, color: AppColors.textMuted.withValues(alpha: 0.5), size: 48),
            const SizedBox(height: 16),
            Text("No active cases found", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return Column(
      children: myEmergencies.take(3).map((e) => _buildCaseItem(e)).toList(),
    );
  }

  Widget _buildCaseItem(EmergencyModel e) {
    final needed = double.tryParse(e.amountNeeded) ?? 0;
    final raised = double.tryParse(e.amountRaised) ?? 0;
    final progress = needed == 0 ? 0.0 : raised / needed;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.person_outline_rounded, color: AppColors.primaryGold, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.patientName,
                      style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      e.disease,
                      style: AppTextStyles.bodySm,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusBadge(e.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹ ${NumberFormat('#,##,###').format(raised)} / ${NumberFormat('#,##,###').format(needed)}",
                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.darkGold, fontWeight: FontWeight.w600)),
              Text("${(progress * 100).toInt()}%", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold)),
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
    ).animate().fadeIn(duration: 400.ms).moveX(begin: 10, end: 0);
  }

  Widget _buildStatusBadge(String status) {
    Color color = AppColors.primaryGold;
    if (status == "APPROVED") color = AppColors.success;
    if (status == "REJECTED") color = AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(
        status,
        style: AppTextStyles.bodySm.copyWith(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }
}
