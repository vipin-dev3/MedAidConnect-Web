import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';

class AdminVerificationDetailScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const AdminVerificationDetailScreen({super.key, required this.emergency});

  @override
  State<AdminVerificationDetailScreen> createState() => _AdminVerificationDetailScreenState();
}

class _AdminVerificationDetailScreenState extends State<AdminVerificationDetailScreen> {
  final AdminService _adminService = AdminService();
  bool _loading = true;
  bool _processing = false;
  Map<String, dynamic>? _verData;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final response = await _adminService.getOCRResultsByEmergency(widget.emergency.id);
      setState(() {
        if (response.isNotEmpty) _verData = response.last;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Case Verification Detail")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _verData == null
              ? const Center(child: Text("No verification data available."))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryHeader(),
                      const SizedBox(height: 32),
                      _buildScoreSection(),
                      const SizedBox(height: 32),
                      _buildOCRDataSection(),
                      const SizedBox(height: 48),
                      _buildActions(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummaryHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1), child: const Icon(Icons.person, color: AppColors.primaryGold)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.emergency.patientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(widget.emergency.disease, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          _row("Hospital", widget.emergency.hospitalName),
          _row("Doctor", _verData?['doctor_details']?['doctor_name'] ?? "N/A"),
        ],
      ),
    );
  }

  Widget _row(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildScoreSection() {
    final overall = _verData?['overall_score'] ?? 0;
    final sig = _verData?['signature_score'] ?? 0;
    final ocr = _verData?['ocr_score'] ?? 0;

    return Row(
      children: [
        _scoreCircle("Overall", overall, Colors.orange),
        const SizedBox(width: 12),
        _scoreCircle("OCR", ocr, Colors.blue),
        const SizedBox(width: 12),
        _scoreCircle("Signature", sig, Colors.green),
      ],
    );
  }

  Widget _scoreCircle(String label, int score, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            Text("$score%", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildOCRDataSection() {
    final metadata = _verData?['metadata'] ?? {};
    final ocrData = metadata['ocr_data'] ?? {};
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("OCR Match Results", style: AppTextStyles.h3),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: Column(
            children: [
              _ocrMatchRow("Patient Name", ocrData['patient_name'], (metadata['matched_fields'] ?? []).contains("patient_name")),
              _ocrMatchRow("Bill Amount", ocrData['bill_amount'], (metadata['matched_fields'] ?? []).contains("amount_needed")),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ocrMatchRow(String label, dynamic value, bool matched) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(matched ? Icons.check_circle : Icons.error, color: matched ? Colors.green : Colors.red, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
          const Spacer(),
          Text(value?.toString() ?? "Not Found", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _processing ? null : () => _handleAction(false),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Reject", style: TextStyle(color: Colors.white)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _processing ? null : () => _handleAction(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: _processing 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text("Approve", style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Future<void> _handleAction(bool approve) async {
    setState(() => _processing = true);
    try {
      if (approve) {
        await _adminService.approveEmergencyRequest(widget.emergency.id);
      } else {
        await _adminService.rejectEmergencyRequest(widget.emergency.id, "Verification Failed");
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }
}
