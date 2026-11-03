import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';
import '../../core/constants/api_constants.dart';

import '../../services/dashboard_refresh_service.dart';
import 'package:url_launcher/url_launcher.dart';

class VerificationDetailScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const VerificationDetailScreen({super.key, required this.emergency});

  @override
  State<VerificationDetailScreen> createState() => _VerificationDetailScreenState();
}

class _VerificationDetailScreenState extends State<VerificationDetailScreen> {
  final AdminService _adminService = AdminService();
  bool _processing = false;
  int _currentScore = 0;
  final TextEditingController _notesController = TextEditingController();

  // Override Controllers
  late TextEditingController _patientController;
  late TextEditingController _diseaseController;
  late TextEditingController _amountController;
  late TextEditingController _doctorController;
  late String _priority;

  final List<Map<String, dynamic>> _checklist = [
    {"title": "Patient Identity Matches", "checked": false},
    {"title": "Hospital Registration Valid", "checked": false},
    {"title": "Bill Amount Verification", "checked": false},
    {"title": "Diagnosis Authenticity", "checked": false},
  ];

  bool _isLockedLocally = false;

  @override
  void initState() {
    super.initState();
    _currentScore = widget.emergency.verificationScore;
    
    _patientController = TextEditingController(text: widget.emergency.patientName);
    _diseaseController = TextEditingController(text: widget.emergency.disease);
    _amountController = TextEditingController(text: widget.emergency.amountNeeded.toInt().toString());
    _doctorController = TextEditingController(text: widget.emergency.doctorName);
    _priority = widget.emergency.priority;

    if (_currentScore == 100 && widget.emergency.status.toUpperCase() == "APPROVED") {
      _isLockedLocally = true;
      for (var item in _checklist) {
        item['checked'] = true;
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _patientController.dispose();
    _diseaseController.dispose();
    _amountController.dispose();
    _doctorController.dispose();
    super.dispose();
  }

  void _updateScore() {
    int checkedCount = _checklist.where((item) => item['checked'] == true).length;
    if (checkedCount == _checklist.length) {
      setState(() => _currentScore = 100);
      return;
    }
    double aiComponent = (widget.emergency.verificationScore / 100) * 40;
    double humanComponent = (checkedCount / _checklist.length) * 60;
    setState(() => _currentScore = (aiComponent + humanComponent).toInt());
  }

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
        score: approved ? _currentScore : null,
        patientName: _patientController.text,
        disease: _diseaseController.text,
        amount: double.tryParse(_amountController.text),
        doctorName: _doctorController.text,
        priority: _priority,
      );
      
      if (mounted) {
        DashboardRefreshService.triggerRefresh();
        if (approved) {
          setState(() {
            _isLockedLocally = true;
            _currentScore = 100;
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approved ? "Case Verified & Data Synchronized" : "Case Rejected"),
            backgroundColor: approved ? AppColors.success : AppColors.danger,
          ),
        );
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context, true);
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isRejected = widget.emergency.status.toUpperCase() == "REJECTED";
    final bool canReview = !isRejected && !_isLockedLocally;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Verification Console", style: AppTextStyles.h3),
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
            _buildSectionTitle("Extracted Metadata (Edit to correct)"),
            const SizedBox(height: 16),
            _buildEditConsole(enabled: canReview),
            const SizedBox(height: 32),
            _buildSectionTitle("Medical Evidence"),
            const SizedBox(height: 16),
            _buildDocumentsList(),
            const SizedBox(height: 32),
            _buildSectionTitle("System Integrity Check"),
            const SizedBox(height: 16),
            _buildAiInsightCard(),
            const SizedBox(height: 24),
            _buildRawAiInsights(),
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

  Widget _buildEditConsole({required bool enabled}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _editRow("Patient", _patientController, enabled),
          const SizedBox(height: 16),
          _editRow("Disease", _diseaseController, enabled),
          const SizedBox(height: 16),
          _editRow("Amount (₹)", _amountController, enabled, isNumber: true),
          const SizedBox(height: 16),
          _editRow("Doctor", _doctorController, enabled),
          const SizedBox(height: 16),
          _priorityPicker(enabled),
        ],
      ),
    );
  }

  Widget _editRow(String label, TextEditingController controller, bool enabled, {bool isNumber = false}) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))),
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              filled: true,
              fillColor: enabled ? AppColors.background : Colors.grey[50],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
        ),
      ],
    );
  }

  Widget _priorityPicker(bool enabled) {
    final priorities = ["LOW", "MEDIUM", "HIGH", "CRITICAL"];
    return Row(
      children: [
        const SizedBox(width: 80, child: Text("Priority", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: priorities.map((p) {
              final sel = _priority == p;
              return GestureDetector(
                onTap: enabled ? () => setState(() => _priority = p) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primaryGold : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: sel ? AppColors.primaryGold : Colors.grey.shade300),
                  ),
                  child: Text(p, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: sel ? Colors.white : Colors.grey)),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCaseOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.medical_services_rounded, color: AppColors.primaryGold, size: 24),
              ),
              const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.emergency.patientName, 
                  style: AppTextStyles.h3,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.emergency.disease, 
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.primaryGold, 
                    fontWeight: FontWeight.bold
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _statusBadge(),
            ],
          ),
          const Divider(height: 32),
          _row("Hospital", widget.emergency.hospitalName),
          _row("Goal", "₹${widget.emergency.amountNeeded.toInt()}"),
        ],
      ),
    );
  }

  Widget _row(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              val, 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    Color color = Colors.orange;
    if (widget.emergency.status == "APPROVED") color = Colors.green;
    if (widget.emergency.status == "CLOSED") color = Colors.blue;
    if (widget.emergency.status == "REJECTED") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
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
            onTap: () => _showDocumentPreview(fileUrl, doc),
            child: Container(
              width: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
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

  void _showDocumentPreview(String url, MedicalDocumentModel doc) {
    final String title = doc.documentType;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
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
                margin: const EdgeInsets.symmetric(horizontal: 16),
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
            if (doc.ipfsCid != null) ...[
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      "IPFS CID: ${doc.ipfsCid}",
                      style: const TextStyle(fontSize: 10, color: Colors.grey, fontFamily: 'monospace'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final Uri ipfsUrl = Uri.parse("https://gateway.pinata.cloud/ipfs/${doc.ipfsCid}");
                          if (await canLaunchUrl(ipfsUrl)) {
                            await launchUrl(ipfsUrl, mode: LaunchMode.externalApplication);
                          }
                        },
                        icon: const Icon(Icons.cloud_done_rounded),
                        label: const Text("View on Public IPFS Gateway"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else 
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
        color: AppColors.success.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.success.withOpacity(0.1)),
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
                  value: _currentScore / 100,
                  strokeWidth: 6,
                  color: _currentScore >= 90 ? AppColors.success : AppColors.warning,
                  backgroundColor: Colors.white,
                ),
              ),
              Text("$_currentScore%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: _currentScore >= 90 ? AppColors.success : AppColors.warning)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentScore >= 90 ? "Verification Confidence High" : "Review in Progress",
                  style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: _currentScore >= 90 ? AppColors.success : AppColors.warning),
                ),
                Text(
                  _currentScore == 100 
                      ? "Manual audit complete. Case ready for final approval." 
                      : "Check off items below to increase verification score.",
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRawAiInsights() {
    final docsWithText = widget.emergency.documents.where((d) => d.extractedText != null).toList();
    if (docsWithText.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.find_in_page_outlined, size: 16, color: Colors.blue),
            const SizedBox(width: 8),
            Text("Admin Deep Insight (Raw OCR)", style: AppTextStyles.bodySm.copyWith(color: Colors.blue, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        ...docsWithText.map((d) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.02),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blue.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(d.documentType.replaceAll("_", " "), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
              const SizedBox(height: 8),
              Text(
                d.extractedText ?? "",
                style: const TextStyle(fontFamily: 'monospace', fontSize: 10, height: 1.4),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildChecklist({required bool enabled}) {
    return Column(
      children: _checklist.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.04)),
        ),
        child: InkWell(
          onTap: enabled ? () {
            setState(() {
              item['checked'] = !(item['checked'] ?? false);
              _updateScore();
            });
          } : null,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Checkbox(
                  value: item['checked'],
                  onChanged: enabled ? (val) {
                    setState(() {
                      item['checked'] = val;
                      _updateScore();
                    });
                  } : null,
                  activeColor: AppColors.primaryGold,
                ),
                Expanded(
                  child: Text(
                    item['title'], 
                    style: AppTextStyles.bodyMd.copyWith(
                      fontWeight: FontWeight.w500,
                      color: enabled ? Colors.black : Colors.grey,
                    )
                  ),
                ),
              ],
            ),
          ),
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
              shadowColor: AppColors.success.withOpacity(0.4),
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
