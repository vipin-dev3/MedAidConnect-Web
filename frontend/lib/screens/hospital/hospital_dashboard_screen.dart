import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/hospital_service.dart';
import '../../services/doctor_service.dart';
import '../../models/emergency_model.dart';
import '../../models/user_model.dart';
import 'create_emergency_screen.dart';
import 'upload_reports_screen.dart';
import 'hospital_ocr_history_screen.dart';
import 'hospital_profile_screen.dart';
import 'hospital_emergency_detail_screen.dart';
import 'emergency_settlement_screen.dart';
import 'hospital_payments_hub_screen.dart';
import 'manage_doctors_screen.dart';
import '../main/notification_screen.dart';
import '../../services/notification_service.dart';
import '../../models/notification_model.dart';
import '../../services/websocket_service.dart';

class HospitalDashboardScreen extends StatefulWidget {
  const HospitalDashboardScreen({super.key});

  @override
  State<HospitalDashboardScreen> createState() => _HospitalDashboardScreenState();
}

class _HospitalDashboardScreenState extends State<HospitalDashboardScreen> {
  final HospitalService hospitalService = HospitalService();
  final DoctorService doctorService = DoctorService();
  final NotificationService notificationService = NotificationService();
  UserModel? user;
  Map<String, dynamic>? stats;
  List<EmergencyModel> myEmergencies = [];
  List<dynamic> myDoctors = [];
  bool hasUnreadNotifications = false;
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
      
      // Refresh stats on new events
      loadDashboard();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(data['message'], style: const TextStyle(fontSize: 12)),
            ],
          ),
          backgroundColor: AppColors.primaryGold,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Future<void> loadDashboard() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Fetch profile first to ensure user exists
      final profile = await AuthService().getProfile();
      
      // Fetch stats and emergencies
      final dashboardStats = await hospitalService.getHospitalDashboardStats();
      final emergencies = await hospitalService.getHospitalEmergencies();
      final doctors = await doctorService.getDoctors();
      final notifications = await notificationService.getNotifications();

      if (mounted) {
        setState(() {
          user = profile;
          stats = dashboardStats;
          myEmergencies = emergencies;
          myDoctors = doctors;
          hasUnreadNotifications = notifications.any((n) => !n.isRead);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Hospital Dashboard Load Error: $e");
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
                const Text("Unable to Load Dashboard", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 28),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationScreen()),
                ).then((_) => loadDashboard()),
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
          const SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsGrid(),
              const SizedBox(height: 32),
              const Text("Management Console", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildQuickActions(),
              const SizedBox(height: 32),
              _buildCasesHeader(),
              const SizedBox(height: 16),
              _buildCasesList(),
              const SizedBox(height: 32),
              _buildDoctorsHeader(),
              const SizedBox(height: 16),
              _buildDoctorsList(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildDoctorsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Medical Staff", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageDoctorsScreen())).then((_) => loadDashboard()),
          child: const Text("Manage", style: TextStyle(color: AppColors.primaryGold, fontSize: 13, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildDoctorsList() {
    if (myDoctors.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black.withOpacity(0.04)),
        ),
        child: Column(
          children: [
            Icon(Icons.person_search_rounded, size: 40, color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 12),
            const Text("No doctors registered", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      );
    }
    return Column(
      children: myDoctors.take(3).map((d) => _doctorItem(d)).toList(),
    );
  }

  Widget _doctorItem(dynamic d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.primaryGold, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d['doctor_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text("${d['department']} | ${d['registration_number']}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text("ACTIVE", style: TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 10, end: 0);
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(child: _miniStat("Active Cases", stats?['active_cases']?.toString() ?? '0', Colors.redAccent)),
        const SizedBox(width: 16),
        Expanded(child: _miniStat("Total Raised", "₹ ${stats?['total_raised'] ?? 0}", AppColors.primaryGold)),
      ],
    );
  }

  Widget _miniStat(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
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
        _actionBtn("New Case", Icons.add_box_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateEmergencyScreen()))),
        _actionBtn("Uploads", Icons.upload_file_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadReportsScreen()))),
        _actionBtn("OCR History", Icons.document_scanner_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HospitalOCRHistoryScreen()))),
        _actionBtn("Manage Doctors", Icons.people_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageDoctorsScreen()))),
        _actionBtn("Payments Hub", Icons.payments_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HospitalPaymentsHubScreen()))),
        _actionBtn("Profile", Icons.local_hospital_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HospitalProfileScreen()))),
      ],
    );
  }

  Widget _actionBtn(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaryGold),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildCasesHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Recent Cases", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text("View All", style: TextStyle(color: AppColors.primaryGold, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCasesList() {
    if (myEmergencies.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        child: const Text("No cases found", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      children: myEmergencies.map((e) => _caseItem(e)).toList(),
    );
  }

  Widget _caseItem(EmergencyModel e) {
    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context, 
          MaterialPageRoute(builder: (_) => HospitalEmergencyDetailScreen(emergency: e))
        );
        if (result == true) loadDashboard();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.03)),
        ),
        child: Row(
          children: [
            const Icon(Icons.medical_information_rounded, color: AppColors.primaryGold),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _statusBadge(e.status),
                if (e.status == "APPROVED" || e.status == "FUNDED") 
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text("Tap to Settle", style: TextStyle(fontSize: 8, color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(status, style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
