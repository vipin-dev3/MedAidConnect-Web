import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/hospital_service.dart';

class CreateEmergencyScreen extends StatefulWidget {
  const CreateEmergencyScreen({super.key});

  @override
  State<CreateEmergencyScreen> createState() => _CreateEmergencyScreenState();
}

class _CreateEmergencyScreenState extends State<CreateEmergencyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _priority = "MEDIUM";
  File? _reportFile;
  File? _signatureFile;
  File? _billFile;
  File? _combinedFile;
  File? _optionalFile;

  bool _loading = false;
  final HospitalService _hospitalService = HospitalService();

  Future<void> _pickFile(String type) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
    );

    if (result != null) {
      setState(() {
        final file = File(result.files.single.path!);
        if (type == "MEDICAL_REPORT") _reportFile = file;
        if (type == "DOCTOR_SIGNATURE") _signatureFile = file;
        if (type == "BILL") _billFile = file;
        if (type == "COMBINED_DOCUMENT") _combinedFile = file;
        if (type == "SUPPORTING_DOCUMENT") _optionalFile = file;
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    
    bool hasIndividual = _reportFile != null && _signatureFile != null && _billFile != null;
    bool hasCombined = _combinedFile != null;

    if (!hasIndividual && !hasCombined) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please upload either all individual mandatory documents OR a single Combined Document.")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // 1. Create Case
      final String emergencyId = await _hospitalService.createEmergencyRequest(
        patientName: _patientNameController.text.trim(),
        disease: _diseaseController.text.trim(),
        description: _descriptionController.text.trim(),
        amountNeeded: double.parse(_amountController.text.trim()),
        priority: _priority,
      );

      // 2. Upload Documents
      if (hasCombined) {
        await _hospitalService.uploadMedicalDocument(emergencyId: emergencyId, documentType: "COMBINED_DOCUMENT", file: _combinedFile!);
      } else {
        await _hospitalService.uploadMedicalDocument(emergencyId: emergencyId, documentType: "MEDICAL_REPORT", file: _reportFile!);
        await _hospitalService.uploadMedicalDocument(emergencyId: emergencyId, documentType: "DOCTOR_SIGNATURE", file: _signatureFile!);
        await _hospitalService.uploadMedicalDocument(emergencyId: emergencyId, documentType: "BILL", file: _billFile!);
      }
      
      if (_optionalFile != null) {
        await _hospitalService.uploadMedicalDocument(emergencyId: emergencyId, documentType: "SUPPORTING_DOCUMENT", file: _optionalFile!);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Case Created & Documents Uploaded Successfully"), backgroundColor: AppColors.success),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to create request: ${e.toString()}"), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("New Emergency", style: AppTextStyles.h3),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildSectionTitle("Patient Details"),
              _buildField("Patient Full Name", _patientNameController, Icons.person_outline_rounded),
              _buildField("Diagnosis / Condition", _diseaseController, Icons.medical_services_outlined),
              _buildField("Funding Goal (₹)", _amountController, Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
              _buildField("Medical Summary", _descriptionController, Icons.description_outlined, maxLines: 3),
              
              const SizedBox(height: 24),
              _buildSectionTitle("Priority Level"),
              _buildPrioritySelector(),

              const SizedBox(height: 32),
              _buildSectionTitle("Mandatory Uploads (M)"),
              _uploadTile("Medical Report", _reportFile, () => _pickFile("MEDICAL_REPORT")),
              _uploadTile("Doctor Signature", _signatureFile, () => _pickFile("DOCTOR_SIGNATURE")),
              _uploadTile("Current Bills", _billFile, () => _pickFile("BILL")),

              const SizedBox(height: 16),
              const Center(child: Text("— OR —", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold))),
              const SizedBox(height: 16),
              
              _uploadTile("Combined Document (PDF/PNG)", _combinedFile, () => _pickFile("COMBINED_DOCUMENT")),

              const SizedBox(height: 24),
              _buildSectionTitle("Supporting Docs (O)"),
              _uploadTile("Other Documents", _optionalFile, () => _pickFile("SUPPORTING_DOCUMENT")),

              const SizedBox(height: 48),
              _buildSubmitButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Create Case", style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text("All uploads are encrypted and verified using AI and manual review.", 
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
      ],
    ).animate().fadeIn();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(title, style: AppTextStyles.label.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {TextInputType? keyboardType, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primaryGold, size: 20),
        ),
        validator: (val) => val!.isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: ["LOW", "MEDIUM", "HIGH", "CRITICAL"].map((p) {
        bool selected = _priority == p;
        return GestureDetector(
          onTap: () => setState(() => _priority = p),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryGold : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? AppColors.primaryGold : Colors.black12),
            ),
            child: Text(p, style: TextStyle(
              fontSize: 10, 
              fontWeight: FontWeight.bold, 
              color: selected ? Colors.white : AppColors.textSecondary
            )),
          ),
        );
      }).toList(),
    );
  }

  Widget _uploadTile(String label, File? file, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(file == null ? Icons.cloud_upload_outlined : Icons.check_circle_rounded, 
            color: file == null ? AppColors.textMuted : AppColors.success, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(file == null ? label : file.path.split('/').last, 
            style: AppTextStyles.bodySm, overflow: TextOverflow.ellipsis)),
          TextButton(onPressed: onTap, child: Text(file == null ? "Upload" : "Change", style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _loading ? null : _submitRequest,
        child: _loading 
          ? const CircularProgressIndicator(color: Colors.white) 
          : Text("Submit Emergency Request", style: AppTextStyles.button),
      ),
    );
  }
}
