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
              _buildListView(_pendingReview, "No new cases to review"),
              _buildListView(_verified, "No approved cases yet"),
              _buildListView(_completed, "No settled cases"),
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
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(height: 1),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("DIAGNOSIS", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.disease.isNotEmpty ? item.disease : "N/A", 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
