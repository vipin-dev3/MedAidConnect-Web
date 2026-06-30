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
    _loadRealOCRData();
  }

  Future<void> _loadRealOCRData() async {
    try {
      final results = await _adminService.getOCRResultsByEmergency(widget.emergency.id);
      if (mounted) {
        setState(() {
          if (results.isNotEmpty) {
            _ocrData = results.first;
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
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
        title: Text("AI Fraud Audit", style: AppTextStyles.h3),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : _ocrData == null 
            ? _buildNoDataState()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFraudRiskMeter(),
                    const SizedBox(height: 24),
                    _buildAdvancedFlagsRow(),
                    const SizedBox(height: 32),
                    _buildSectionTitle("AI Evidence Trail"),
                    const SizedBox(height: 16),
                    _buildExtractedInfoCard(),
                    const SizedBox(height: 32),
                    _buildSectionTitle("Fraud Indicators"),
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

  Widget _buildNoDataState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome_motion_rounded, size: 64, color: AppColors.textMuted.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text("No AI records found.", style: AppTextStyles.bodyMd),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Go Back")),
        ],
      ),
    );
  }

  Widget _buildFraudRiskMeter() {
    final level = _ocrData?['fraud_level'] ?? "LOW";
    final color = level == "LOW" ? AppColors.success : (level == "MEDIUM" ? AppColors.warning : AppColors.danger);
    final score = _ocrData?['fraud_score'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: color.withOpacity(0.1), width: 2),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 100,
                width: 100,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 10,
                  backgroundColor: AppColors.background,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              Column(
                children: [
                  Text("$score%", style: AppTextStyles.h1.copyWith(color: color, fontSize: 24)),
                  Text(level, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("AI Fraud Score", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  score > 60 ? "High probability of document manipulation." : "Document appears to be original and valid.",
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedFlagsRow() {
    return Row(
      children: [
        _miniFlag("Duplicate", _ocrData?['is_duplicate'] == true, Icons.copy_rounded),
        const SizedBox(width: 12),
        _miniFlag("Mismatch", _ocrData?['ocr_form_mismatch'] == true, Icons.compare_arrows_rounded),
        const SizedBox(width: 12),
        _miniFlag("Verified Dr.", _ocrData?['doctor_verified'] == true, Icons.verified_user_rounded),
      ],
    );
  }

  Widget _miniFlag(String label, bool isBad, IconData icon) {
    // Note: For Doctor Verified, true is GOOD. For others, true is BAD.
    bool alert = (label == "Verified Dr.") ? !isBad : isBad;
    Color color = alert ? AppColors.danger : AppColors.success;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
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
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          _infoRow(Icons.person_rounded, "Patient", _ocrData?['patient_name']),
          const Divider(height: 24),
          _infoRow(Icons.local_hospital_rounded, "Hospital", _ocrData?['hospital_name']),
          const Divider(height: 24),
          _infoRow(Icons.person_pin_rounded, "Physician", _ocrData?['doctor_name']),
          const Divider(height: 24),
          _infoRow(Icons.medical_services_rounded, "Diagnosis", _ocrData?['diagnosis']),
          const Divider(height: 24),
          _infoRow(Icons.currency_rupee_rounded, "Amount", "₹ ${_ocrData?['bill_amount']}"),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryGold),
        const SizedBox(width: 12),
        Text("$label: ", style: AppTextStyles.bodySm),
        Expanded(child: Text(value ?? "N/A", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
      ],
    );
  }

  Widget _buildReasonsList() {
    final List reasons = _ocrData?['fraud_reasons'] ?? [];
    if (reasons.isEmpty) return const Text("No risk factors detected.");
    
    return Column(
      children: reasons.map((r) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            const Icon(Icons.warning_rounded, color: AppColors.danger, size: 16),
            const SizedBox(width: 12),
            Expanded(child: Text(r.toString(), style: AppTextStyles.bodySm.copyWith(color: AppColors.danger))),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _processingDecision ? null : () => _handleDecision(false),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
            child: const Text("Reject"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _processingDecision ? null : () => _handleDecision(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: _processingDecision
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text("Approve"),
          ),
        ),
      ],
    );
  }
}
