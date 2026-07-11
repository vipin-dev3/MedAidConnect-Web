import 'package:flutter/material.dart';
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
  
  // Manual Checklist state
  final Map<String, bool> _manualChecks = {
    "Patient Name": false,
    "Doctor Info": false,
    "Bill Amount": false,
    "Signature/Seal": false,
  };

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
            // Auto-check fields if Match Score is high
            final score = _ocrData?['verification_score'] ?? 0;
            if (score > 80) {
              _manualChecks.updateAll((key, value) => true);
            }
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleDecision(bool approve) async {
    if (approve && _manualChecks.values.contains(false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please verify all items in the manual checklist first."), backgroundColor: AppColors.warning),
      );
      return;
    }

    setState(() => _processingDecision = true);
    try {
      if (approve) {
        await _adminService.approveEmergencyRequest(widget.emergency.id);
      } else {
        await _adminService.rejectEmergencyRequest(widget.emergency.id, "Administrative Rejection after Manual Audit");
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(approve ? "Manual Verification Successful" : "Emergency Rejected"),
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
        title: const Text("Document Verification Audit"),
        elevation: 0,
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
                    _buildVerificationSummaryHeader(),
                    const SizedBox(height: 32),
                    _buildBlockchainBadge(),
                    const SizedBox(height: 32),
                    _buildComparisonView(),
                    const SizedBox(height: 32),
                    _buildManualChecklist(),
                    const SizedBox(height: 32),
                    _buildFraudIndicators(),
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
          Icon(Icons.auto_awesome_motion_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text("No AI records found.", style: AppTextStyles.bodyMd),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Go Back")),
        ],
      ),
    );
  }

  Widget _buildVerificationSummaryHeader() {
    final score = _ocrData?['verification_score'] ?? 0;
    final level = _ocrData?['fraud_level'] ?? "LOW";
    final color = level == "LOW" ? AppColors.success : (level == "MEDIUM" ? AppColors.warning : AppColors.danger);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 15)],
      ),
      child: Row(
        children: [
          _buildScoreRing(score, color),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("AI Trust Confidence", style: AppTextStyles.bodySm.copyWith(color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  level == "LOW" ? "High Integrity Verified" : (level == "MEDIUM" ? "Review Recommended" : "Flagged: Critical Risk"),
                  style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: color),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: score / 100,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRing(num score, Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(height: 70, width: 70, child: CircularProgressIndicator(value: score / 100, strokeWidth: 8, backgroundColor: AppColors.background, valueColor: AlwaysStoppedAnimation(color))),
        Text("$score", style: AppTextStyles.h3.copyWith(color: color, fontSize: 20)),
      ],
    );
  }

  Widget _buildBlockchainBadge() {
    final hash = _ocrData?['blockchain_hash'] ?? "Pending On-Chain Record";
    final isSimulated = hash.toString().contains("0xsim");

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.security_rounded, color: Colors.blue, size: 16),
              const SizedBox(width: 12),
              const Text("Blockchain Audit Trail", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 11)),
              const Spacer(),
              if (!isSimulated && hash != "Pending On-Chain Record")
                const Icon(Icons.verified_rounded, color: Colors.blue, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            hash, 
            style: TextStyle(fontFamily: 'monospace', fontSize: 9, color: Colors.blue.shade700, letterSpacing: 0.5),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Data Reconciliation", style: AppTextStyles.h3),
            const Icon(Icons.compare_arrows_rounded, color: AppColors.primaryGold),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
          ),
          child: Column(
            children: [
              _comparisonRow("Patient", widget.emergency.patientName, _ocrData?['patient_name']),
              const Divider(height: 1, indent: 20, endIndent: 20),
              _comparisonRow("Hospital", widget.emergency.hospitalName, _ocrData?['hospital_name']),
              const Divider(height: 1, indent: 20, endIndent: 20),
              _comparisonRow("Physician", "N/A", _ocrData?['doctor_name']), 
              const Divider(height: 1, indent: 20, endIndent: 20),
              _comparisonRow("Bill Amount", "₹ ${widget.emergency.amountNeeded}", "₹ ${_ocrData?['bill_amount']}"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _comparisonRow(String label, String formValue, String? ocrValue) {
    bool match = (ocrValue != null && ocrValue != "N/A") && 
                 (formValue.toLowerCase().contains(ocrValue.toLowerCase()) || 
                  ocrValue.toLowerCase().contains(formValue.toLowerCase()) ||
                  formValue == "N/A");
    
    // Special handling for amounts
    if (label == "Bill Amount") {
      final fAmt = double.tryParse(formValue.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      final oAmt = double.tryParse(ocrValue?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '0') ?? 0;
      match = (fAmt - oAmt).abs() < 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
              const Spacer(),
              Icon(match ? Icons.check_circle_rounded : Icons.error_outline_rounded, color: match ? AppColors.success : AppColors.danger, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(formValue, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary))),
              const Icon(Icons.arrow_right_alt_rounded, color: Colors.grey, size: 16),
              Expanded(child: Text(ocrValue ?? "Not Found", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualChecklist() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Human Auditor Checklist", style: AppTextStyles.h3),
        const SizedBox(height: 16),
        ..._manualChecks.keys.map((key) => _checkItem(key)).toList(),
      ],
    );
  }

  Widget _checkItem(String key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.03)),
      ),
      child: CheckboxListTile(
        value: _manualChecks[key],
        onChanged: (val) => setState(() => _manualChecks[key] = val!),
        title: Text(key, style: AppTextStyles.bodyMd),
        activeColor: AppColors.primaryGold,
        checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildFraudIndicators() {
    final List reasons = _ocrData?['fraud_reasons'] ?? [];
    if (reasons.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Text("AI Safety Warnings", style: AppTextStyles.h3),
        const SizedBox(height: 16),
        ...reasons.map((r) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 20),
              const SizedBox(width: 16),
              Expanded(child: Text(r.toString(), style: AppTextStyles.bodySm.copyWith(color: AppColors.danger, fontWeight: FontWeight.bold))),
            ],
          ),
        )).toList(),
      ],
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
