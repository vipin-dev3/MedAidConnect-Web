import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../models/emergency_model.dart';
import 'admin_ocr_review_screen.dart';
import 'admin_verification_detail_screen.dart';
import 'admin_revenue_screen.dart';
import 'manage_hospitals_screen.dart';
import 'manage_users_screen.dart';
import 'platform_kpi_dashboard.dart';
import 'admin_feedback_view_screen.dart';
import 'pool_allocation_dialog.dart';
import 'emergency_ledger_screen.dart';
import 'broadcast_notification_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/feedback_service.dart';
import '../../services/notification_service.dart';
import '../main/notification_screen.dart';
import '../main/notification_screen.dart';
import '../../services/notification_service.dart';
import '../../services/websocket_service.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  final AdminService adminService = AdminService();
  UserModel? user;
  Map<String, dynamic>? stats;
  List<EmergencyModel> pendingEmergencies = [];
  List<EmergencyModel> allocationQueue = [];
  bool hasNewFeedback = false; // To track if there is feedback to review
  bool isLoading = true;
  String? errorMessage;
  DateTime? lastPressed;

  @override
  void initState() {
    super.initState();
    loadDashboard();
    _setupWebSocket();
  }

  void _setupWebSocket() {
    WebSocketService().connect();
    WebSocketService().messages.listen((data) {
      if (!mounted) return;
      loadDashboard();
    });
  }

  Future<void> loadDashboard() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final profile = await AuthService().getProfile();
      final platformStats = await adminService.getPlatformStats();
      final allEmergencies = await adminService.getAllEmergencies();
      // Fetch feedback to determine if red dot should be shown
      final feedbacks = await FeedbackService().getFeedbacks();
      final prefs = await SharedPreferences.getInstance();
      final lastViewedStr = prefs.getString('last_viewed_feedback');
      
      bool hasFeedbackAlert = false;
      if (feedbacks.isNotEmpty) {
        if (lastViewedStr == null) {
          hasFeedbackAlert = true; // Never viewed, show dot
        } else {
          final lastViewed = DateTime.parse(lastViewedStr);
          // Check if any feedback is newer than our last view
          hasFeedbackAlert = feedbacks.any((f) => 
            DateTime.parse(f['created_at']).isAfter(lastViewed)
          );
        }
      }

      if (mounted) {
        setState(() {
          user = profile;
          stats = platformStats;
          pendingEmergencies = allEmergencies.where((e) => e.status == 'PENDING').toList();
          allocationQueue = allEmergencies.where((e) => e.status == 'APPROVED' && e.amountRaised < e.amountNeeded).toList();
          hasNewFeedback = hasFeedbackAlert;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Admin Dashboard Error: $e");
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primaryGold)),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text("Platform Hub Unavailable", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(errorMessage!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: loadDashboard, child: const Text("Retry")),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Back")),
              ],
            ),
          ),
        ),
      );
    }

    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');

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
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Hello, ${user?.username ?? 'Admin'}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPoolManagementHeader(),
              const SizedBox(height: 16),
              _buildPoolStatsGrid(currencyFormat),
              const SizedBox(height: 32),
              const Text("Management Console", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildQuickActions(),
              const SizedBox(height: 32),
              _buildSectionHeader("Pending Approvals", stats?['pending_emergencies']?.toString() ?? '0'),
              const SizedBox(height: 16),
              _buildPendingList(),
              const SizedBox(height: 32),
              _buildSectionHeader("Allocation Queue", stats?['active_emergencies']?.toString() ?? '0'),
              const SizedBox(height: 16),
              _buildAllocationQueue(currencyFormat),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildPoolManagementHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.waves_rounded, color: AppColors.primaryGold, size: 20),
        ),
        const SizedBox(width: 12),
        const Text("Emergency Pool Management", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPoolStatsGrid(NumberFormat format) {
    return Row(
      children: [
        Expanded(
          child: _poolStatCard(
            "Current Balance", 
            format.format(stats?['pool_balance'] ?? 0), 
            AppColors.primaryGold, 
            isHero: true
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              _poolStatCard("Total Pool Donations", format.format(stats?['total_pool_donations'] ?? 0), Colors.green),
              const SizedBox(height: 12),
              _poolStatCard("Total Disbursed", format.format(stats?['total_disbursed'] ?? 0), Colors.blue),
            ],
          ),
        ),
      ],
    );
  }

  Widget _poolStatCard(String label, String value, Color color, {bool isHero = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isHero ? 24 : 16),
      decoration: BoxDecoration(
        color: isHero ? color : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isHero ? null : Border.all(color: Colors.black.withOpacity(0.05)),
        boxShadow: isHero ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: isHero ? Colors.white70 : Colors.grey, fontSize: isHero ? 12 : 10, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: isHero ? Colors.white : Colors.black87, fontSize: isHero ? 24 : 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String count) {
    return Row(
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
          child: Text(count, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        ),
        const Spacer(),
        const Text("View All", style: TextStyle(color: AppColors.primaryGold, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _actionItem("Emergencies", Icons.list_alt_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyLedgerScreen()))),
        _actionItem("Broadcast", Icons.campaign_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BroadcastNotificationScreen()))),
        _actionItem("Revenue", Icons.monetization_on_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminRevenueScreen()))),
        _actionItem("Hospitals", Icons.local_hospital_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageHospitalsScreen()))),
        _actionItem("Users", Icons.people_alt_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen()))),
        _actionItem(
          "Feedback", 
          Icons.feedback_rounded, 
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminFeedbackViewScreen())).then((_) => loadDashboard()),
          showDot: hasNewFeedback,
        ),
      ],
    );
  }

  Widget _actionItem(String label, IconData icon, VoidCallback onTap, {bool showDot = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.primaryGold),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
            if (showDot)
              Positioned(
                top: 20,
                right: 45,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingList() {
    if (pendingEmergencies.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        child: const Text("No cases pending review", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      children: pendingEmergencies.take(3).map((e) => _pendingCard(e)).toList(),
    );
  }

  Widget _pendingCard(EmergencyModel e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryGold.withOpacity(0.1),
            child: const Icon(Icons.person_outline_rounded, color: AppColors.primaryGold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(e.disease, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          SizedBox(
            width: 80,
            child: ElevatedButton(
              onPressed: () async {
                // If it has a verification record, show the detail screen
                final refresh = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => e.id.contains("-") // Crude check for UUID vs mock
                        ? AdminVerificationDetailScreen(emergency: e)
                        : AdminOCRReviewScreen(emergency: e),
                  ),
                );
                if (refresh == true) loadDashboard();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGold,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Review", style: TextStyle(color: Colors.white, fontSize: 11)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllocationQueue(NumberFormat format) {
    if (allocationQueue.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        child: const Text("All approved cases are fully funded", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      children: allocationQueue.take(5).map((e) => _allocationCard(e, format)).toList(),
    );
  }

  Widget _allocationCard(EmergencyModel e, NumberFormat format) {
    final remaining = e.amountNeeded - e.amountRaised;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.blue.withOpacity(0.1),
                child: const Icon(Icons.medical_services_rounded, color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.patientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(e.hospitalName, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              _priorityBadge(e.priority),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _detailItem("Required", format.format(e.amountNeeded)),
              _detailItem("Direct", format.format(e.amountDirect)),
              _detailItem("Remaining", format.format(remaining), color: AppColors.primaryGold),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () async {
                final poolBalance = double.tryParse(stats?['pool_balance']?.toString() ?? '0') ?? 0;
                final refresh = await showDialog<bool>(
                  context: context,
                  builder: (_) => PoolAllocationDialog(
                    emergency: e,
                    poolBalance: poolBalance,
                  ),
                );
                if (refresh == true) loadDashboard();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Allocate Pool Funds", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityBadge(String p) {
    Color color = Colors.grey;
    if (p == "CRITICAL") color = Colors.red;
    if (p == "HIGH") color = Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(p, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _detailItem(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color ?? Colors.black87)),
      ],
    );
  }
}
