import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/hospital_service.dart';
import 'emergency_settlement_screen.dart';
import 'upload_reports_screen.dart';
import 'edit_emergency_screen.dart';

class HospitalEmergencyDetailScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const HospitalEmergencyDetailScreen({super.key, required this.emergency});

  @override
  State<HospitalEmergencyDetailScreen> createState() => _HospitalEmergencyDetailScreenState();
}

class _HospitalEmergencyDetailScreenState extends State<HospitalEmergencyDetailScreen> {
  final HospitalService _hospitalService = HospitalService();
  late EmergencyModel _emergency;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _emergency = widget.emergency;
  }

  Future<void> _refreshDetails() async {
    setState(() => _loading = true);
    try {
      final emergencies = await _hospitalService.getHospitalEmergencies();
      final updated = emergencies.firstWhere((e) => e.id == _emergency.id);
      if (mounted) {
        setState(() {
          _emergency = updated;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final double progress = _emergency.amountNeeded == 0 
        ? 0.0 
        : (_emergency.amountRaised / _emergency.amountNeeded).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Case Details"),
        actions: [
          if (["PENDING", "OCR_PROCESSING", "UNDER_REVIEW", "APPROVED"].contains(_emergency.status))
            IconButton(
              icon: const Icon(Icons.edit_note_rounded, color: AppColors.primaryGold),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditEmergencyScreen(emergency: _emergency))
                );
                if (result == true) _refreshDetails();
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshDetails,
          ),
        ],
      ),
      body: _loading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(fmt, progress),
                const SizedBox(height: 32),
                _buildSectionTitle("Medical Condition"),
                _buildMedicalSummary(),
                const SizedBox(height: 32),
                _buildSectionTitle("Audit & Verification"),
                _buildVerificationCard(),
                const SizedBox(height: 40),
                _buildActionButtons(),
                const SizedBox(height: 40),
              ],
            ),
          ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(title, style: AppTextStyles.h3),
    );
  }

  Widget _buildHeaderCard(NumberFormat fmt, double progress) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryGold.withOpacity(0.1),
                child: const Icon(Icons.person_rounded, color: AppColors.primaryGold, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_emergency.patientName, style: AppTextStyles.h3),
                    Text("Case ID: ${_emergency.id.substring(0, 8)}...", 
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary, fontFamily: 'monospace')),
                  ],
                ),
              ),
              _statusBadge(_emergency.status),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _amountColumn("Target Goal", fmt.format(_emergency.amountNeeded), AppColors.darkGold),
              _amountColumn("Raised So Far", fmt.format(_emergency.amountRaised), AppColors.success),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGold),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text("${(progress * 100).toInt()}% Funded", 
              style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryGold)),
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 20, end: 0);
  }

  Widget _amountColumn(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.h3.copyWith(color: color, fontSize: 18)),
      ],
    );
  }

  Widget _buildMedicalSummary() {
    return Container(
      width: double.infinity,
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
              const Icon(Icons.medical_services_rounded, size: 18, color: AppColors.primaryGold),
              const SizedBox(width: 8),
              Text(_emergency.disease, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
              const Spacer(),
              _priorityChip(_emergency.priority),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _emergency.description,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationCard() {
    final bool isVerified = _emergency.isAiVerified;
    final Color color = isVerified ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(isVerified ? Icons.verified_user_rounded : Icons.pending_actions_rounded, color: color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVerified ? "Verification Complete" : "Verification Pending",
                      style: TextStyle(fontWeight: FontWeight.bold, color: color),
                    ),
                    Text(
                      isVerified 
                        ? "Case audited and cleared for public funding." 
                        : "Upload reports to trigger verification analysis.",
                      style: AppTextStyles.bodySm,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_emergency.verificationScore > 0) ...[
            const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider()),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _miniAuditStat("Integrity", "${_emergency.verificationScore}%"),
                _miniAuditStat("Doctor", _emergency.doctorName.isNotEmpty ? "Linked" : "N/A"),
                _miniAuditStat("Blockchain", "Synced"),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniAuditStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 14)),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ],
    );
  }

  Widget _buildActionButtons() {
    final bool canSettle = _emergency.status == "APPROVED" || _emergency.status == "FUNDED";

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadReportsScreen())),
            icon: const Icon(Icons.cloud_upload_rounded),
            label: const Text("Upload Medical Documents"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGold,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        if (canSettle) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => EmergencySettlementScreen(emergency: _emergency))
                );
                if (result == true) _refreshDetails();
              },
              icon: const Icon(Icons.fact_check_rounded),
              label: const Text("Settle Treatment Case"),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.success,
                side: const BorderSide(color: AppColors.success),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color color = Colors.orange;
    if (status == "APPROVED") color = AppColors.success;
    if (status == "FUNDED") color = AppColors.success;
    if (status == "CLOSED") color = AppColors.info;
    if (status == "REJECTED") color = AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }

  Widget _priorityChip(String p) {
    Color color = Colors.grey;
    if (p == "CRITICAL") color = AppColors.danger;
    if (p == "HIGH") color = Colors.orange;
    if (p == "MEDIUM") color = Colors.blue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(p, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }
}
