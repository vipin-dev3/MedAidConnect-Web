import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/toast_utils.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../services/websocket_service.dart';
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
  DateTime? lastPressed;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAllStats();
    _setupWebSocket();
  }

  void _setupWebSocket() {
    WebSocketService().connect();
    WebSocketService().messages.listen((data) {
      if (!mounted) return;
      _loadAllStats();
      ToastUtils.showInfo(context, "${data['title']}: ${data['message']}");
    });
  }

  Future<void> _loadAllStats() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      // Use sequential loading to be safer with token refresh and concurrency
      final p1 = await _adminService.getReviewAnalyticsQueue(status: "PENDING");
      final p2 = await _adminService.getReviewAnalyticsQueue(status: "OCR_PROCESSING");
      final p3 = await _adminService.getReviewAnalyticsQueue(status: "UNDER_REVIEW");
      final v1 = await _adminService.getReviewAnalyticsQueue(status: "APPROVED");
      final v2 = await _adminService.getReviewAnalyticsQueue(status: "FUNDED");
      final c1 = await _adminService.getReviewAnalyticsQueue(status: "CLOSED");

      if (mounted) {
        setState(() {
          _pendingReview = [...p1, ...p2, ...p3];
          _verified = [...v1, ...v2];
          _completed = c1;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Review Console Load Error: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        ToastUtils.showError(context, "Error loading queue: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final now = DateTime.now();
        if (lastPressed == null || now.difference(lastPressed!) > const Duration(seconds: 2)) {
          lastPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Press back again to exit"),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        Navigator.of(context).pop();
      },
      child: Scaffold(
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
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(160),
            child: Column(
              children: [
                _buildStatsHeader(),
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primaryGold,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.primaryGold,
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(text: "Pending"),
                    Tab(text: "Verified"),
                    Tab(text: "Completed"),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildListView(_pendingReview, "No new cases to review"),
                _buildListView(_verified, "No approved cases yet"),
                _buildListView(_completed, "No settled cases"),
              ],
            ),
      ),
    );
  }

  Widget _buildStatsHeader() {
    int highRisk = _pendingReview.where((e) => e.fraudScore >= 60).length;
    double avgConfidence = 0;
    if (_pendingReview.isNotEmpty) {
      avgConfidence = _pendingReview.map((e) => e.verificationScore).reduce((a, b) => a + b) / _pendingReview.length;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Row(
        children: [
          _statItem("Queue", _pendingReview.length.toString(), Colors.orange),
          const SizedBox(width: 12),
          _statItem("Integrity Avg", "${avgConfidence.toInt()}%", AppColors.primaryGold),
          const SizedBox(width: 12),
          _statItem("High Risk", highRisk.toString(), Colors.redAccent),
        ],
      ),
    );
  }

  Widget _statItem(String label, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Text(val, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<EmergencyModel> items, String emptyMsg) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadAllStats,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Container(
              height: 400,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.assignment_turned_in_rounded, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(emptyMsg, style: const TextStyle(color: Colors.black54, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllStats,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          try {
            final item = items[index];
            return _buildCaseCard(item);
          } catch (e) {
            return ListTile(
              title: const Text("Error displaying case"),
              subtitle: Text(e.toString()),
              leading: const Icon(Icons.error, color: Colors.red),
            );
          }
        },
      ),
    );
  }

  Widget _buildCaseCard(EmergencyModel item) {
    final bool isHighRisk = item.fraudScore >= 60;
    final Color riskColor = isHighRisk ? AppColors.danger : (item.fraudScore >= 20 ? AppColors.warning : AppColors.success);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => VerificationDetailScreen(emergency: item)),
          );
          _loadAllStats();
        },
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryGold.withOpacity(0.1),
                    child: const Icon(Icons.person, color: AppColors.primaryGold, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.patientName.isNotEmpty ? item.patientName : "Unknown Patient", 
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                        ),
                        Text(
                          item.hospitalName.isNotEmpty ? item.hospitalName : "N/A", 
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _statusBadge(item),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("MATCH SCORE", style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.analytics_outlined, size: 14, color: AppColors.primaryGold),
                          const SizedBox(width: 4),
                          Text("${item.verificationScore}%", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("FRAUD RISK", style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: riskColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          isHighRisk ? "HIGH" : (item.fraudScore >= 20 ? "MEDIUM" : "LOW"),
                          style: TextStyle(color: riskColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("DIAGNOSIS", style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.disease.isNotEmpty ? item.disease : "N/A", 
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(EmergencyModel item) {
    Color color = Colors.orange;
    if (item.status == "APPROVED") color = AppColors.success;
    if (item.status == "FUNDED") color = AppColors.success;
    if (item.status == "CLOSED") color = AppColors.info;
    if (item.status == "REJECTED") color = AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        item.status, 
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)
      ),
    );
  }
}
