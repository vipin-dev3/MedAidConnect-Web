import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/api_constants.dart';
import '../../models/hospital_model.dart';
import '../../services/api_service.dart';
import '../../services/admin_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminEditHospitalScreen extends StatefulWidget {
  final HospitalModel hospital;

  const AdminEditHospitalScreen({super.key, required this.hospital});

  @override
  State<AdminEditHospitalScreen> createState() => _AdminEditHospitalScreenState();
}

class _AdminEditHospitalScreenState extends State<AdminEditHospitalScreen> {
  final AdminService _adminService = AdminService();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _regNoController;
  bool _loading = false;
  bool _verifying = false;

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

  Future<void> _launchLicense() async {
    if (widget.hospital.licenseFile == null) return;
    String url = widget.hospital.licenseFile!;
    if (!url.startsWith('http')) {
      String base = ApiConstants.baseUrl.split('/api/')[0];
      url = "$base$url";
    }
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _approveHospital() async {
    setState(() => _verifying = true);
    try {
      await _adminService.approveHospital(widget.hospital.id);
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Institution Approved Successfully"), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Approval Failed: $e"), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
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
              const SizedBox(height: 32),
              _buildLicenseSection(),
              const SizedBox(height: 40),
              if (!widget.hospital.verified) ...[
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _verifying ? null : _approveHospital,
                    icon: _verifying ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.verified_user_rounded),
                    label: Text(_verifying ? "Approving..." : "Approve Institution", style: AppTextStyles.button.copyWith(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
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
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.black.withOpacity(0.05))),
          ),
          validator: (value) => value == null || value.isEmpty ? "Required" : null,
        ),
      ],
    );
  }

  Widget _buildLicenseSection() {
    final bool hasLicense = widget.hospital.licenseFile != null && widget.hospital.licenseFile!.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_rounded, color: AppColors.primaryGold, size: 20),
              const SizedBox(width: 12),
              Text("Medical License Proof", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            hasLicense 
              ? "The institution has uploaded a digital copy of their registration license." 
              : "No license document has been uploaded yet.",
            style: AppTextStyles.bodySm,
          ),
          const SizedBox(height: 20),
          if (hasLicense)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _launchLicense,
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text("View Document"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGold,
                  side: const BorderSide(color: AppColors.primaryGold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
