import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/feedback_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminFeedbackViewScreen extends StatefulWidget {
  const AdminFeedbackViewScreen({super.key});

  @override
  State<AdminFeedbackViewScreen> createState() => _AdminFeedbackViewScreenState();
}

class _AdminFeedbackViewScreenState extends State<AdminFeedbackViewScreen> with SingleTickerProviderStateMixin {
  final FeedbackService _service = FeedbackService();
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _feedbacks = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFeedbacks();
    _markAsSeen();
  }

  Future<void> _markAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_viewed_feedback', DateTime.now().toIso8601String());
  }

  Future<void> _loadFeedbacks() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getFeedbacks();
      if (mounted) {
        setState(() {
          _feedbacks = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("User Feedback", style: AppTextStyles.h3),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryGold,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryGold,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Donors"),
            Tab(text: "Hospitals"),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : TabBarView(
            controller: _tabController,
            children: [
              _buildFeedbackList(null),
              _buildFeedbackList("DONOR"),
              _buildFeedbackList("HOSPITAL_ADMIN"),
            ],
          ),
    );
  }

  Widget _buildFeedbackList(String? role) {
    final filtered = role == null 
      ? _feedbacks 
      : _feedbacks.where((f) => f['user_role'] == role).toList();

    if (filtered.isEmpty) {
      return const Center(child: Text("No feedback found in this category."));
    }

    return RefreshIndicator(
      onRefresh: _loadFeedbacks,
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: filtered.length,
        itemBuilder: (context, index) => _feedbackCard(filtered[index]),
      ),
    );
  }

  Widget _feedbackCard(Map<String, dynamic> f) {
    final bool isDonor = f['user_role'] == "DONOR";
    final date = DateFormat('dd MMM, hh:mm a').format(DateTime.parse(f['created_at']));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isDonor ? Colors.blue : Colors.purple).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isDonor ? "DONOR" : "HOSPITAL",
                  style: TextStyle(
                    color: isDonor ? Colors.blue : Colors.purple,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),
          Text(f['subject'] ?? "No Subject", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text("From: ${f['username']}", style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold)),
          const SizedBox(height: 12),
          Text(f['message'] ?? "", style: AppTextStyles.bodyMd),
          if (f['admin_response'] != null && f['admin_response'].toString().isNotEmpty) ...[
            const Divider(height: 32),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ADMIN RESPONSE", style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.success)),
                  const SizedBox(height: 4),
                  Text(f['admin_response'], style: AppTextStyles.bodySm),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
