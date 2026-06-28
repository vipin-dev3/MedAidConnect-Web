import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:frontend/screens/admin/verification_detail_screen.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';
import '../../core/widgets/premium_stat_card.dart';

class ReviewDashboardScreen extends StatefulWidget {
  const ReviewDashboardScreen({super.key});

  @override
  State<ReviewDashboardScreen> createState() => _ReviewDashboardScreenState();
}

class _ReviewDashboardScreenState extends State<ReviewDashboardScreen> {
  final AdminService _adminService = AdminService();
  late Future<List<EmergencyModel>> _queueFuture;

  @override
  void initState() {
    super.initState();
    _queueFuture = _adminService.getPendingReviewQueue();
  }

  void _refresh() {
    setState(() {
      _queueFuture = _adminService.getPendingReviewQueue();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Review Console", style: AppTextStyles.h2),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primaryGold),
            onPressed: _refresh,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          _buildStatsHeader(),
          Expanded(
            child: FutureBuilder<List<EmergencyModel>>(
              future: _queueFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}", style: AppTextStyles.bodyMd));
                }

                final queue = snapshot.data ?? [];
                if (queue.isEmpty) return _buildEmptyState();

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  color: AppColors.primaryGold,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: queue.length,
                    itemBuilder: (context, index) => _buildQueueCard(queue[index], index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Row(
        children: [
          const Expanded(
            child: PremiumStatCard(
              title: "In Queue",
              value: "12",
              icon: Icons.hourglass_empty_rounded,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: PremiumStatCard(
              title: "Verified Today",
              value: "45",
              icon: Icons.verified_rounded,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20)]),
            child: const Icon(Icons.check_circle_outline_rounded, size: 64, color: AppColors.success),
          ),
          const SizedBox(height: 24),
          Text("Queue Clear!", style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text("All medical cases have been processed.", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildQueueCard(EmergencyModel item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        onTap: () async {
          final refresh = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => VerificationDetailScreen(emergency: item)),
          );
          if (refresh == true) _refresh();
        },
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1),
                    child: const Icon(Icons.person_outline_rounded, color: AppColors.primaryGold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.patientName, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                        Text(item.hospital, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  _buildAiConfidenceBadge(item.verificationScore),
                ],
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("DIAGNOSIS", style: AppTextStyles.label.copyWith(fontSize: 10)),
                      const SizedBox(height: 2),
                      Text(item.disease, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("REQUIRED", style: AppTextStyles.label.copyWith(fontSize: 10)),
                      const SizedBox(height: 2),
                      Text("₹ ${item.amountNeeded}", style: AppTextStyles.bodyMd.copyWith(color: AppColors.darkGold, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).moveY(begin: 10, end: 0);
  }

  Widget _buildAiConfidenceBadge(int score) {
    final color = score > 80 ? AppColors.success : (score > 50 ? AppColors.warning : AppColors.danger);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: 14, color: color),
          const SizedBox(width: 4),
          Text("$score%", style: AppTextStyles.bodySm.copyWith(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
        ],
      ),
    );
  }
}
