import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/toast_utils.dart';
import '../../models/emergency_model.dart';
import '../../services/hospital_service.dart';

class EmergencySettlementScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const EmergencySettlementScreen({super.key, required this.emergency});

  @override
  State<EmergencySettlementScreen> createState() => _EmergencySettlementScreenState();
}

class _EmergencySettlementScreenState extends State<EmergencySettlementScreen> {
  final HospitalService _service = HospitalService();
  final _formKey = GlobalKey<FormState>();
  final _summaryController = TextEditingController();
  final _thankYouController = TextEditingController();
  final _expensesController = TextEditingController(text: "0");
  
  PlatformFile? _recoveryImage;
  bool _submitting = false;

  Future<void> _pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null) {
      setState(() => _recoveryImage = result.files.single);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await _service.settleEmergency(
        id: widget.emergency.id,
        summary: _summaryController.text,
        extraExpenses: double.tryParse(_expensesController.text) ?? 0.0,
        thankYouNote: _thankYouController.text,
        recoveryImage: _recoveryImage,
      );
      if (!mounted) return;
      ToastUtils.showSuccess(context, "Recovery Story Shared and Case Settled! ❤️");
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        String errorMsg = "Settlement failed";
        if (e is DioException) {
          errorMsg = e.response?.data?['error'] ?? e.message;
        }
        ToastUtils.showError(context, errorMsg);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Case Settlement", style: AppTextStyles.h3),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Complete Treatment Recovery", style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Text("Provide a summary of the recovery and final expenses to notify donors.", style: AppTextStyles.bodySm),
              const SizedBox(height: 32),
              _buildLabel("Treatment Summary"),
              TextFormField(
                controller: _summaryController,
                maxLines: 4,
                decoration: _inputDeco("Describe the treatment outcome..."),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 24),
              _buildLabel("Thank You Note for Donors"),
              TextFormField(
                controller: _thankYouController,
                maxLines: 3,
                decoration: _inputDeco("Share a heartfelt message to those who helped..."),
              ),
              const SizedBox(height: 24),
              _buildLabel("Recovery Photo (Optional)"),
              _buildImagePicker(),
              const SizedBox(height: 24),
              _buildLabel("Final Extra Expenses (Optional)"),
              TextFormField(
                controller: _expensesController,
                keyboardType: TextInputType.number,
                decoration: _inputDeco("₹ 0.00"),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGold),
                  child: _submitting 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("Finalize & Notify Donors", style: AppTextStyles.button),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
  );

  Widget _buildImagePicker() {
    return Stack(
      children: [
        InkWell(
          onTap: _pickImage,
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black12),
            ),
            child: _recoveryImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _recoveryImage!.bytes != null
                        ? Image.memory(_recoveryImage!.bytes!, fit: BoxFit.cover)
                        : const SizedBox(),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_rounded, size: 40, color: AppColors.primaryGold.withOpacity(0.5)),
                      const SizedBox(height: 12),
                      const Text("Upload Recovery Photo", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
          ),
        ),
        if (_recoveryImage != null)
          Positioned(
            top: 10,
            right: 10,
            child: GestureDetector(
              onTap: () => setState(() => _recoveryImage = null),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
      ],
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
  );
}
