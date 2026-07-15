import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';
import '../../core/constants/api_constants.dart';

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
    final bool canReview = widget.emergency.status == "UNDER_REVIEW";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
            _buildSectionTitle("Medical Evidence"),
            const SizedBox(height: 16),
            _buildDocumentsList(),
            const SizedBox(height: 32),
            _buildSectionTitle("AI Integrity Check"),
            const SizedBox(height: 16),
            _buildAiInsightCard(),
            const SizedBox(height: 32),
            _buildSectionTitle("Verification Checklist"),
            const SizedBox(height: 16),
            _buildChecklist(enabled: canReview),
            if (canReview) ...[
              const SizedBox(height: 32),
              _buildNotesField(),
              const SizedBox(height: 48),
              _buildActionButtons(),
            ],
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
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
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
                    Text("${widget.emergency.disease}", style: AppTextStyles.bodyMd.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              _statusBadge(),
            ],
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _overviewItem("Hospital", widget.emergency.hospital),
              _overviewItem("Goal", "₹${widget.emergency.amountNeeded.toInt()}"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewItem(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _statusBadge() {
    Color color = Colors.orange;
    if (widget.emergency.status == "APPROVED") color = Colors.green;
    if (widget.emergency.status == "CLOSED") color = Colors.blue;
    if (widget.emergency.status == "REJECTED") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(widget.emergency.status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildDocumentsList() {
    final List<MedicalDocumentModel> docs = widget.emergency.documents;
    if (docs.isEmpty) return const Text("No public documents attached.");

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: docs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final doc = docs[index];
          final type = doc.documentType;
          
          String fileUrl = doc.file;
          if (!fileUrl.startsWith('http')) {
            String baseUrl = ApiConstants.baseUrl.replaceAll("/api", "");
            fileUrl = "$baseUrl$fileUrl";
          }

          return GestureDetector(
            onTap: () => _showDocumentPreview(fileUrl, type),
            child: Container(
              width: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: Colors.grey[100],
                        child: Image.network(
                          fileUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Center(
                            child: Icon(Icons.description_rounded, color: AppColors.primaryGold, size: 32),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      child: Text(
                        type.replaceAll("_", " "),
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDocumentPreview(String url, String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                children: [
                  Expanded(child: Text(title.replaceAll("_", " "), style: AppTextStyles.h3)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(24),
                ),
                clipBehavior: Clip.antiAlias,
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
                    },
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image_rounded, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          const Text("Unable to load preview", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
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

  Widget _buildChecklist({required bool enabled}) {
    return Column(
      children: _checklist.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        ),
        child: CheckboxListTile(
          enabled: enabled,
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
        filled: true,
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(vertical: 16),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _processing 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text("Verify & Approve", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}
