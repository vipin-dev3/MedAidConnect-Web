import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/hospital_service.dart';

class HospitalOCRHistoryScreen extends StatefulWidget {
  const HospitalOCRHistoryScreen({super.key});

  @override
  State<HospitalOCRHistoryScreen> createState() => _HospitalOCRHistoryScreenState();
}

class _HospitalOCRHistoryScreenState extends State<HospitalOCRHistoryScreen> {
  final HospitalService _hospitalService = HospitalService();
  late Future<List<Map<String, dynamic>>> _ocrHistory;

  @override
  void initState() {
    super.initState();
    _ocrHistory = _hospitalService.getOCRHistory();
  }

  void _onRefresh() {
    if (mounted) setState(() => _ocrHistory = _hospitalService.getOCRHistory());
  }

  void _confirmDeleteOCR(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Delete Record?"),
        content: const Text("This will permanently remove this OCR verification from your history."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _hospitalService.deleteOCRResult(id);
                _onRefresh();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Record deleted successfully"), backgroundColor: AppColors.success),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Delete failed"), backgroundColor: AppColors.danger),
                  );
                }
              }
            },
            child: const Text("Delete", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("OCR Verification History", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _ocrHistory,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error loading OCR history", style: AppTextStyles.bodyMd));
          }

          final results = snapshot.data ?? [];

          if (results.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: results.length,
            itemBuilder: (context, index) => _buildOCRCard(results[index], index),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.document_scanner_outlined, size: 64, color: AppColors.textMuted.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text("No OCR records found", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildOCRCard(Map<String, dynamic> data, int index) {
    final level = data['fraud_level'] ?? "LOW";
    final isVerified = data['is_verified'] == true;
    final fraudScore = data['fraud_score'] ?? 0;
    
    // Improved Logic: "Verified" if AI verification passed and fraud risk is negligible
    final bool isSuccess = isVerified && fraudScore < 30;
    
    final color = level == "LOW" ? AppColors.success : (level == "MEDIUM" ? AppColors.warning : AppColors.danger);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (isSuccess ? AppColors.success : AppColors.warning).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isSuccess ? "Verified" : "Action Required",
                  style: AppTextStyles.bodySm.copyWith(
                    color: isSuccess ? AppColors.success : AppColors.warning,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              Text(
                "Risk: $level",
                style: AppTextStyles.bodySm.copyWith(color: color, fontWeight: FontWeight.bold, fontSize: 11),
              ),
              const SizedBox(width: 8),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey),
                onPressed: () => _confirmDeleteOCR(data['id'].toString()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildStructuredDetails(data),
          if (data['fraud_reasons'] != null && (data['fraud_reasons'] as List).isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['fraud_reasons'].any((r) => !r.toString().startsWith("NOTE:")) 
                      ? "Verification Issues" 
                      : "Verification Notes", 
                    style: AppTextStyles.label.copyWith(
                      color: data['fraud_reasons'].any((r) => !r.toString().startsWith("NOTE:")) 
                        ? AppColors.danger 
                        : AppColors.info, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 10
                    )
                  ),
                  const SizedBox(height: 8),
                  ...(data['fraud_reasons'] as List).map((r) {
                    final String reason = r.toString();
                    final bool isNote = reason.startsWith("NOTE:");
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isNote ? Icons.info_outline_rounded : Icons.error_outline_rounded, 
                            color: isNote ? AppColors.info : AppColors.danger, 
                            size: 12
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              reason, 
                              style: AppTextStyles.bodySm.copyWith(
                                color: isNote ? AppColors.info : AppColors.danger, 
                                fontSize: 10
                              )
                            )
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
          const Divider(height: 32),
          _buildDebugView(data),
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 14, color: AppColors.primaryGold.withOpacity(0.6)),
              const SizedBox(width: 6),
              Text("Match Score: ${data['verification_score']}%", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.w600)),
              const Spacer(),
              const Icon(Icons.currency_rupee_rounded, size: 14, color: Colors.grey),
              Text(data['bill_amount']?.toString() ?? "0", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).moveY(begin: 10, end: 0);
  }

  Widget _buildStructuredDetails(Map<String, dynamic> data) {
    return Column(
      children: [
        _detailRow(Icons.person_rounded, "Patient", data['patient_name']?.toString().isEmpty == true ? "Not found" : data['patient_name']),
        _detailRow(Icons.local_hospital_rounded, "Hospital", data['hospital_name'] ?? "Not found"),
        _detailRow(Icons.medical_services_rounded, "Doctor", data['doctor_name']?.toString().isEmpty == true ? "Not found" : data['doctor_name']),
        _detailRow(Icons.description_rounded, "Diagnosis", data['diagnosis'] ?? "Not found"),
        _detailRow(
          Icons.draw_rounded, 
          "Signatures", 
          data['signature_detected'] == true ? "Detected & Verified" : "Not Detected",
          isStatus: true,
          statusColor: data['signature_detected'] == true ? AppColors.success : AppColors.danger,
        ),
      ],
    );
  }

  Widget _buildDebugView(Map<String, dynamic> data) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text("Debug: Raw AI Data", style: AppTextStyles.bodySm.copyWith(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 10)),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            data['extracted_text'] ?? "No raw data captured.",
            style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: Colors.grey.shade700),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value, {bool isStatus = false, Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryGold.withOpacity(0.7)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(label, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySm.copyWith(
                color: isStatus ? (statusColor ?? AppColors.textPrimary) : AppColors.textPrimary,
                fontWeight: isStatus ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: label == "Diagnosis" ? 3 : 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
