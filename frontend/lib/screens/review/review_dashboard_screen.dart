import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../admin/verification_detail_screen.dart';

class ReviewDashboardScreen extends StatefulWidget {
  const ReviewDashboardScreen({super.key});

  @override
  State<ReviewDashboardScreen> createState() => _ReviewDashboardScreenState();
}

class _ReviewDashboardScreenState extends State<ReviewDashboardScreen> with SingleTickerProviderStateMixin {
  final AdminService _adminService = AdminService();
  late TabController _tabController;
  
  List<EmergencyModel> _pendingReview = [];
  List<EmergencyModel> _verified = [];
  List<EmergencyModel> _completed = [];
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAllStats();
  }

  Future<void> _loadAllStats() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _adminService.getReviewAnalyticsQueue(status: "UNDER_REVIEW"),
        _adminService.getReviewAnalyticsQueue(status: "APPROVED"),
        _adminService.getReviewAnalyticsQueue(status: "CLOSED"),
      ]);

      if (mounted) {
        setState(() {
          _pendingReview = results[0];
          _verified = results[1];
          _completed = results[2];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading queue: $e"), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Review Console", style: AppTextStyles.h3),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryGold,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryGold,
          tabs: const [
            Tab(text: "Pending"),
            Tab(text: "Verified"),
            Tab(text: "Completed"),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : TabBarView(
            controller: _tabController,
            children: [
              _buildListView(_pendingReview, "No cases pending review"),
              _buildListView(_verified, "No verified cases yet"),
              _buildListView(_completed, "No completed cases"),
            ],
          ),
    );
  }

  Widget _buildListView(List<EmergencyModel> items, String emptyMsg) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            Text(emptyMsg, style: AppTextStyles.bodyMd),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllStats,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        itemBuilder: (context, index) => _buildCaseCard(items[index]),
      ),
    );
  }

  Widget _buildCaseCard(EmergencyModel item) {
    final bool canReview = item.status == "UNDER_REVIEW";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1),
                child: const Icon(Icons.person_rounded, color: AppColors.primaryGold, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.patientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(item.hospital, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              _statusBadge(item),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("DIAGNOSIS", style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text(item.disease, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
              if (canReview)
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () async {
                      final refresh = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => VerificationDetailScreen(emergency: item)),
                      );
                      if (refresh == true) _loadAllStats();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGold,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Review Case", style: TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 10, end: 0);
  }

  Widget _statusBadge(EmergencyModel item) {
    Color color = Colors.orange;
    if (item.status == "APPROVED") color = Colors.green;
    if (item.status == "CLOSED") color = Colors.blue;
    if (item.status == "REJECTED") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(
        item.status, 
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)
      ),
    );
  }
}
