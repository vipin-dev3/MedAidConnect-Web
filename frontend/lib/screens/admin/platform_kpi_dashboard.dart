import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_service.dart';
import '../../core/widgets/premium_stat_card.dart';

class PlatformKPIDashboard extends StatefulWidget {
  const PlatformKPIDashboard({super.key});

  @override
  State<PlatformKPIDashboard> createState() => _PlatformKPIDashboardState();
}

class _PlatformKPIDashboardState extends State<PlatformKPIDashboard> {
  final AdminService _adminService = AdminService();
  late Future<Map<String, dynamic>> _kpiFuture;

  @override
  void initState() {
    super.initState();
    _kpiFuture = _adminService.getPlatformKPIs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Platform Performance", style: AppTextStyles.h3),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _kpiFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final kpis = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.0, // Increased height ratio to avoid vertical overflow
                  children: [
                    PremiumStatCard(
                      title: "Avg. Funding Time",
                      value: kpis['avg_funding_time']?.toString() ?? "N/A",
                      icon: Icons.timer_rounded,
                      color: Colors.blue,
                    ),
                    PremiumStatCard(
                      title: "AI Efficiency",
                      value: kpis['verification_efficiency']?.toString() ?? "N/A",
                      icon: Icons.bolt_rounded,
                      color: AppColors.success,
                    ),
                    PremiumStatCard(
                      title: "Active Cases",
                      value: kpis['active_cases']?.toString() ?? "0",
                      icon: Icons.emergency_rounded,
                      color: Colors.redAccent,
                    ),
                    PremiumStatCard(
                      title: "Total Donors",
                      value: kpis['total_donors']?.toString() ?? "0",
                      icon: Icons.people_rounded,
                      color: AppColors.primaryGold,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _buildSectionTitle("Operational Efficiency"),
                const SizedBox(height: 16),
                _buildEfficiencyCard("Manual Review SLA", "1.2 Hours", 0.85, AppColors.success),
                const SizedBox(height: 16),
                _buildEfficiencyCard("Blockchain Sync Rate", "99.9%", 0.99, AppColors.primaryGold),
                const SizedBox(height: 16),
                _buildEfficiencyCard("User Growth Velocity", "+15% MoM", 0.65, Colors.blue),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildEfficiencyCard(String label, String value, double progress, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600)),
              Text(value, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 10, end: 0);
  }
}
