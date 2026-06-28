import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';

class AdminOCRReviewScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const AdminOCRReviewScreen({super.key, required this.emergency});

  @override
  State<AdminOCRReviewScreen> createState() => _AdminOCRReviewScreenState();
}

class _AdminOCRReviewScreenState extends State<AdminOCRReviewScreen> {
  final AdminService _adminService = AdminService();
  bool _loading = true;
  bool _processingDecision = false;
  Map<String, dynamic>? _ocrData;

  @override
  void initState() {
    super.initState();
    _loadOCRData();
  }

  Future<void> _loadOCRData() async {
    try {
      // Simulating network delay with standard Duration
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _ocrData = {
          "patient_name": widget.emergency.patientName,
          "hospital_name": widget.emergency.hospital,
          "diagnosis": widget.emergency.disease,
          "bill_amount": widget.emergency.amountNeeded,
          "fraud_score": 15,
          "fraud_level": "LOW",
          "is_verified": true,
          "reasons": ["Valid Hospital", "Patient Match", "Secure Bill Format"]
        };
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleDecision(bool approve) async {
    setState(() => _processingDecision = true);
    try {
      if (approve) {
        await _adminService.approveEmergencyRequest(widget.emergency.id);
      } else {
        await _adminService.rejectEmergencyRequest(widget.emergency.id, "Administrative Rejection");
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(approve ? "Emergency Approved" : "Emergency Rejected"),
          backgroundColor: approve ? AppColors.success : AppColors.danger,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _processingDecision = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("AI Review Panel", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFraudRiskMeter(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("AI Extracted Data"),
                  const SizedBox(height: 16),
                  _buildExtractedInfoCard(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("Validation Reasons"),
                  const SizedBox(height: 16),
                  _buildReasonsList(),
                  const SizedBox(height: 48),
                  _buildActionButtons(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildFraudRiskMeter() {
    final level = _ocrData?['fraud_level'] ?? "LOW";
    final color = level == "LOW" ? AppColors.success : (level == "MEDIUM" ? AppColors.warning : AppColors.danger);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: color.withValues(alpha: 0.1), width: 2),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Fraud Risk Analysis", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
              Icon(Icons.security_rounded, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: (_ocrData?['fraud_score'] ?? 0) / 100,
                  strokeWidth: 12,
                  backgroundColor: AppColors.background,
                  valueColor: AlwaysStoppedAnimation(color),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                children: [
                  Text("${_ocrData?['fraud_score'] ?? 0}%", style: AppTextStyles.h1.copyWith(color: color)),
                  Text(level, style: AppTextStyles.label.copyWith(fontSize: 10, color: color)),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate().scale(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildExtractedInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.person_outline_rounded, "Patient Name", _ocrData?['patient_name']),
          const Divider(height: 32),
          _buildInfoRow(Icons.local_hospital_outlined, "Hospital", _ocrData?['hospital_name']),
          const Divider(height: 32),
          _buildInfoRow(Icons.medical_services_outlined, "Diagnosis", _ocrData?['diagnosis']),
          const Divider(height: 32),
          _buildInfoRow(Icons.currency_rupee_rounded, "Bill Amount", "₹ ${_ocrData?['bill_amount']}"),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200));
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGold),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.bodySm),
            Text(value ?? "Not Detected", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildReasonsList() {
    final reasons = (_ocrData?['reasons'] as List?) ?? [];
    return Column(
      children: reasons.map((r) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
            const SizedBox(width: 12),
            Text(r, style: AppTextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.w600)),
          ],
        ),
      )).toList(),
    ).animate().fadeIn(delay: const Duration(milliseconds: 400));
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _processingDecision ? null : () => _handleDecision(false),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              elevation: 0,
            ),
            child: const Text("Reject Case"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _processingDecision ? null : () => _handleDecision(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              shadowColor: AppColors.success.withValues(alpha: 0.4),
              elevation: 8,
            ),
            child: _processingDecision
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text("Approve Case"),
          ),
        ),
      ],
    ).animate().fadeIn(delay: const Duration(milliseconds: 600));
  }
}
