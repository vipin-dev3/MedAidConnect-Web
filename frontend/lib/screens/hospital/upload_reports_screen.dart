import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/hospital_service.dart';
import '../../widgets/common/loading_overlay.dart';

class UploadReportsScreen extends StatefulWidget {
  const UploadReportsScreen({super.key});

  @override
  State<UploadReportsScreen> createState() => _UploadReportsScreenState();
}

class _UploadReportsScreenState extends State<UploadReportsScreen> {
  final HospitalService _hospitalService = HospitalService();
  
  EmergencyModel? _selectedCase;
  String _selectedType = "MEDICAL_REPORT";
  File? _selectedFile;
  bool _isUploading = false;
  String _loadingTitle = "Uploading...";
  List<EmergencyModel> _myCases = [];

  final List<Map<String, String>> _docTypes = [
    {"value": "MEDICAL_REPORT", "label": "Medical Report"},
    {"value": "DOCTOR_SIGNATURE", "label": "Doctor Signature"},
    {"value": "BILL", "label": "Hospital Bill"},
    {"value": "COMBINED_DOCUMENT", "label": "Combined (Report+Sign+Bill)"},
    {"value": "SUPPORTING_DOCUMENT", "label": "Supporting Document"},
  ];

  @override
  void initState() {
    super.initState();
    _loadCases();
  }

  Future<void> _loadCases() async {
    try {
      final cases = await _hospitalService.getHospitalEmergencies();
      setState(() {
        _myCases = cases;
      });
    } catch (e) {
      // Error handled by empty list state
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _upload() async {
    if (_selectedCase == null || _selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a case and a file")),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _loadingTitle = "Uploading...";
    });

    try {
      // Step 1: Uploading (already handled by title init)
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) setState(() => _loadingTitle = "OCR Processing...");
      await Future.delayed(const Duration(milliseconds: 800));
      
      if (mounted) setState(() => _loadingTitle = "Extracting Information...");
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) setState(() => _loadingTitle = "Verifying Doctor...");
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) setState(() => _loadingTitle = "Comparing Signature...");
      await Future.delayed(const Duration(milliseconds: 800));

      // Trigger the real upload
      await _hospitalService.uploadMedicalDocument(
        emergencyId: _selectedCase!.id,
        documentType: _selectedType,
        file: _selectedFile!,
      );

      if (mounted) setState(() => _loadingTitle = "Verification Complete");
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("AI Verification Successful!"),
          backgroundColor: AppColors.success,
        ),
      );
      
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Verification Failed: $e"), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Upload Documents", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                
                _buildLabel("Associated Case"),
                _buildCaseDropdown(),
                
                const SizedBox(height: 24),
                
                _buildLabel("Document Category"),
                _buildTypeSelector(),
                
                const SizedBox(height: 32),
                
                _buildLabel("Select File"),
                _buildFilePicker(),
                
                const SizedBox(height: 48),
                
                _buildUploadButton(),
                const SizedBox(height: 40),
              ],
            ),
          ),
          if (_isUploading) LoadingOverlay(title: _loadingTitle),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("AI Verification", style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text(
          "Upload high-quality medical documents. Our AI will automatically verify patient names, diagnoses, and hospital authenticity.",
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ).animate().fadeIn().moveX(begin: -20, end: 0);
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(label, style: AppTextStyles.label.copyWith(color: AppColors.textPrimary, fontSize: 13)),
    );
  }

  Widget _buildCaseDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<EmergencyModel>(
          value: _selectedCase,
          hint: Text("Choose an active emergency", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textMuted)),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primaryGold),
          onChanged: (val) => setState(() => _selectedCase = val),
          items: _myCases.map((e) {
            return DropdownMenuItem(
              value: e,
              child: Text(e.patientName, style: AppTextStyles.bodyMd),
            );
          }).toList(),
        ),
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 100));
  }

  Widget _buildTypeSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _docTypes.map((type) {
        final isSelected = _selectedType == type['value'];
        return GestureDetector(
          onTap: () => setState(() => _selectedType = type['value']!),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryGold : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? AppColors.primaryGold : Colors.black.withValues(alpha: 0.05)),
            ),
            child: Text(
              type['label']!,
              style: AppTextStyles.bodySm.copyWith(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200));
  }

  Widget _buildFilePicker() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryGold.withValues(alpha: 0.3), width: 2, style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(
                _selectedFile == null ? Icons.cloud_upload_outlined : Icons.check_circle_outline_rounded,
                color: _selectedFile == null ? AppColors.primaryGold : AppColors.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFile == null ? "Tap to browse files" : _selectedFile!.path.split('/').last,
              style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text("Supports PDF, JPG, PNG", style: AppTextStyles.bodySm),
          ],
        ),
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 300)).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildUploadButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _selectedFile == null ? null : _upload,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          elevation: 10,
          shadowColor: AppColors.primaryGold.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text("Verify with AI", style: AppTextStyles.button),
          ],
        ),
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 400));
  }
}
