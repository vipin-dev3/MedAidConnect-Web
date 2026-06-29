import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';

class VerificationDetailScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const VerificationDetailScreen({super.key, required this.emergency});

  @override
  State<VerificationDetailScreen> createState() => _VerificationDetailScreenState();
}

class _VerificationDetailScreenState extends State<VerificationDetailScreen> {
  final AdminService _adminService = AdminService();
  bool _processing = false;
  final TextEditingController _notesController = TextEditingController();

  final List<Map<String, dynamic>> _checklist = [
    {"title": "Patient Identity Matches", "checked": false},
    {"title": "Hospital Registration Valid", "checked": false},
    {"title": "Bill Amount Verification", "checked": false},
    {"title": "Diagnosis Authenticity", "checked": false},
  ];

  Future<void> _submitDecision(bool approved) async {
    if (!approved && _notesController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please provide rejection notes.")));
      return;
    }

    setState(() => _processing = true);
    try {
      await _adminService.submitReviewDecision(
        widget.emergency.id,
        approved,
        _notesController.text,
      );
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approved ? "Case Approved Successfully" : "Case Rejected"),
            backgroundColor: approved ? AppColors.success : AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Verification Details", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCaseOverview(),
            const SizedBox(height: 32),
            _buildSectionTitle("Document Preview"),
            const SizedBox(height: 16),
            _buildDocumentPreview(),
            const SizedBox(height: 32),
            _buildSectionTitle("AI Integrity Check"),
            const SizedBox(height: 16),
            _buildAiInsightCard(),
            const SizedBox(height: 32),
            _buildSectionTitle("Verification Checklist"),
            const SizedBox(height: 16),
            _buildChecklist(),
            const SizedBox(height: 32),
            _buildNotesField(),
            const SizedBox(height: 48),
            _buildActionButtons(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCaseOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.medical_services_rounded, color: AppColors.primaryGold, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.emergency.patientName, style: AppTextStyles.h3),
                Text("${widget.emergency.disease} @ ${widget.emergency.hospital}", style: AppTextStyles.bodySm),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildDocumentPreview() {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Placeholder for real document image
            Opacity(
              opacity: 0.5,
              child: Image.network(
                "https://images.unsplash.com/photo-1576091160550-217359f4ecf8?q=80&w=2070&auto=format&fit=crop",
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text("Tap to expand report", style: AppTextStyles.bodyMd.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildAiInsightCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 60,
                width: 60,
                child: CircularProgressIndicator(
                  value: widget.emergency.verificationScore / 100,
                  strokeWidth: 6,
                  color: AppColors.success,
                  backgroundColor: Colors.white,
                ),
              ),
              Text("${widget.emergency.verificationScore}%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: AppColors.success)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.emergency.isAiVerified ? "AI Verification Passed" : "AI Flags Detected",
                  style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: widget.emergency.isAiVerified ? AppColors.success : AppColors.warning),
                ),
                Text(
                  widget.emergency.isAiVerified ? "Metadata match score is above threshold." : "Low confidence score. Manual audit required.",
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklist() {
    return Column(
      children: _checklist.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        ),
        child: CheckboxListTile(
          value: item['checked'],
          onChanged: (val) => setState(() => item['checked'] = val),
          title: Text(item['title'], style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500)),
          activeColor: AppColors.primaryGold,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      )).toList(),
    );
  }

  Widget _buildNotesField() {
    return TextField(
      controller: _notesController,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: "Add administrative notes or feedback...",
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _processing ? null : () => _submitDecision(false),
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
            onPressed: _processing ? null : () => _submitDecision(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              shadowColor: AppColors.success.withValues(alpha: 0.4),
              elevation: 8,
            ),
            child: _processing 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text("Verify & Approve"),
          ),
        ),
      ],
    );
  }
}
