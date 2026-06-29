import 'package:flutter/material.dart';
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
  
  bool _loading = false;
  final HospitalService _hospitalService = HospitalService();

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _hospitalService.createEmergencyRequest(
        patientName: _patientNameController.text.trim(),
        disease: _diseaseController.text.trim(),
        description: _descriptionController.text.trim(),
        amountNeeded: double.parse(_amountController.text.trim()),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Emergency Request Created Successfully"),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context, true); // Return true to trigger refresh
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to create request: ${e.toString()}"),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _diseaseController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("New Emergency", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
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
              
              _buildLabel("Patient Full Name"),
              _buildTextField(
                controller: _patientNameController,
                hint: "Enter patient's legal name",
                icon: Icons.person_outline_rounded,
                validator: (val) => val!.isEmpty ? "Required" : null,
              ),
              
              const SizedBox(height: 24),
              
              _buildLabel("Diagnosis / Condition"),
              _buildTextField(
                controller: _diseaseController,
                hint: "e.g. Cardiac Emergency, Organ Transplant",
                icon: Icons.medical_services_outlined,
                validator: (val) => val!.isEmpty ? "Required" : null,
              ),
              
              const SizedBox(height: 24),
              
              _buildLabel("Required Funding (₹)"),
              _buildTextField(
                controller: _amountController,
                hint: "Enter total target amount",
                icon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val!.isEmpty) return "Required";
                  if (double.tryParse(val) == null) return "Invalid amount";
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              _buildLabel("Medical Summary"),
              _buildTextField(
                controller: _descriptionController,
                hint: "Provide a brief medical summary of the case",
                icon: Icons.description_outlined,
                maxLines: 4,
                validator: (val) => val!.isEmpty ? "Required" : null,
              ),
              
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
        Text(
          "Ensure all information matches medical records. These details will be verified using AI.",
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: AppTextStyles.bodyMd,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primaryGold, size: 22),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primaryGold, width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200)).moveY(begin: 10, end: 0);
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _loading ? null : _submitRequest,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          elevation: 8,
          shadowColor: AppColors.primaryGold.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: _loading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Text("Submit Request", style: AppTextStyles.button),
                ],
              ),
      ),
    ).animate().scale(delay: const Duration(milliseconds: 400));
  }
}
