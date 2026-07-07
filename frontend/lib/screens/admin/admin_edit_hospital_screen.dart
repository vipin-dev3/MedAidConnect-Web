import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/hospital_model.dart';
import '../../services/api_service.dart';

class AdminEditHospitalScreen extends StatefulWidget {
  final HospitalModel hospital;

  const AdminEditHospitalScreen({super.key, required this.hospital});

  @override
  State<AdminEditHospitalScreen> createState() => _AdminEditHospitalScreenState();
}

class _AdminEditHospitalScreenState extends State<AdminEditHospitalScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _regNoController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hospital.name);
    _addressController = TextEditingController(text: widget.hospital.address);
    _emailController = TextEditingController(text: widget.hospital.contactEmail);
    _phoneController = TextEditingController(text: widget.hospital.contactPhone);
    _regNoController = TextEditingController(text: widget.hospital.registrationNumber);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _regNoController.dispose();
    super.dispose();
  }

  Future<void> _updateHospital() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await ApiService.dio.patch("/hospitals/${widget.hospital.id}/", data: {
        "name": _nameController.text.trim(),
        "address": _addressController.text.trim(),
        "contact_email": _emailController.text.trim(),
        "contact_phone": _phoneController.text.trim(),
        "registration_number": _regNoController.text.trim(),
      });

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Hospital updated successfully"), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Edit Institution", style: AppTextStyles.h3),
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
            children: [
              _buildField("Institution Name", _nameController, Icons.business_rounded),
              const SizedBox(height: 20),
              _buildField("Registration Number", _regNoController, Icons.badge_rounded),
              const SizedBox(height: 20),
              _buildField("Official Email", _emailController, Icons.email_rounded, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 20),
              _buildField("Contact Phone", _phoneController, Icons.phone_rounded, keyboardType: TextInputType.phone),
              const SizedBox(height: 20),
              _buildField("Registered Address", _addressController, Icons.location_on_rounded, maxLines: 3),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _updateHospital,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Save Changes", style: AppTextStyles.button.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ).animate().fadeIn().moveY(begin: 20, end: 0),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {int maxLines = 1, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.primaryGold, size: 20),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
          ),
          validator: (value) => value == null || value.isEmpty ? "Required" : null,
        ),
      ],
    );
  }
}
