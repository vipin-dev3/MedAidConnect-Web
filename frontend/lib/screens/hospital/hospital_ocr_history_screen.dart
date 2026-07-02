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
          Icon(Icons.document_scanner_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text("No OCR records found", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildOCRCard(Map<String, dynamic> data, int index) {
    final level = data['fraud_level'] ?? "LOW";
    final isVerified = data['is_verified'] == true;
    final color = level == "LOW" ? AppColors.success : (level == "MEDIUM" ? AppColors.warning : AppColors.danger);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 10, offset: const Offset(0, 4))],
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
                  color: (isVerified ? AppColors.success : AppColors.warning).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isVerified ? "Verified" : "Action Required",
                  style: AppTextStyles.bodySm.copyWith(
                    color: isVerified ? AppColors.success : AppColors.warning,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              Text(
                "Risk: $level",
                style: AppTextStyles.bodySm.copyWith(color: color, fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(data['patient_name'] ?? "Unknown Patient", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(data['diagnosis'] ?? "Medical Diagnosis", style: AppTextStyles.bodySm),
          if (data['fraud_reasons'] != null && (data['fraud_reasons'] as List).isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: (data['fraud_reasons'] as List).take(2).map((r) => Row(
                  children: [
                    const Icon(Icons.warning_rounded, color: AppColors.danger, size: 10),
                    const SizedBox(width: 8),
                    Expanded(child: Text(r.toString(), style: AppTextStyles.bodySm.copyWith(color: AppColors.danger, fontSize: 10))),
                  ],
                )).toList(),
              ),
            ),
          ],
          const Divider(height: 32),
          Row(
            children: [
              Icon(Icons.analytics_outlined, size: 14, color: AppColors.primaryGold.withValues(alpha: 0.6)),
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
}
