import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/toast_utils.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';

class RegisterHospitalScreen extends StatefulWidget {
  const RegisterHospitalScreen({super.key});

  @override
  State<RegisterHospitalScreen> createState() => _RegisterHospitalScreenState();
}

class _RegisterHospitalScreenState extends State<RegisterHospitalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscController = TextEditingController();
  final _upiController = TextEditingController();
  
  File? _licenseFile;
  bool _loading = false;
  bool _obscurePassword = true;

  Future<void> _pickLicense() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png'],
    );

    if (result != null) {
      setState(() => _licenseFile = File(result.files.single.path!));
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_licenseFile == null) {
      ToastUtils.showWarning(context, "Please upload your license");
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService().registerHospital(
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
        hospitalName: _hospitalNameController.text.trim(),
        regNumber: _regNumberController.text.trim(),
        address: _addressController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        licenseFile: _licenseFile!,
        accountHolderName: _accountHolderController.text.trim(),
        bankName: _bankNameController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        ifscCode: _ifscController.text.trim(),
        upiId: _upiController.text.trim(),
      );
      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.showError(context, e.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 64),
            const SizedBox(height: 20),
            Text("Registration Submitted!", style: AppTextStyles.h3, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              "Your institution's details have been submitted for AI verification. You will be notified once approved.",
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen(successMessage: "Registration submitted! Please login.")),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGold,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Go to Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Hospital Onboarding", style: AppTextStyles.h3),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Register Institution", style: AppTextStyles.h1),
                  Text("Submit credentials for AI verification",
                      style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 32),
                  _buildSectionTitle("Account Security"),
                  _buildField("Username", _usernameController, Icons.person_outline_rounded),
                  _buildField("Password", _passwordController, Icons.lock_outline_rounded, isPasswordField: true),
                  const SizedBox(height: 24),
                  _buildSectionTitle("Institutional Details"),
                  _buildField("Hospital Name", _hospitalNameController, Icons.local_hospital_rounded),
                  _buildField("Registration Number", _regNumberController, Icons.assignment_ind_outlined),
                  _buildField("Address", _addressController, Icons.location_on_outlined, maxLines: 3),
                  const SizedBox(height: 24),
                  _buildSectionTitle("Contact Information"),
                  _buildField("Official Email", _emailController, Icons.email_outlined),
                  _buildField("Phone Number", _phoneController, Icons.phone_outlined),
                  const SizedBox(height: 24),
                  _buildSectionTitle("Hospital Bank Account"),
                  _buildField("Account Holder Name", _accountHolderController, Icons.account_circle_outlined),
                  _buildField("Bank Name", _bankNameController, Icons.account_balance_outlined),
                  _buildField("Account Number", _accountNumberController, Icons.numbers_outlined),
                  _buildField("IFSC Code", _ifscController, Icons.verified_outlined),
                  _buildField("UPI ID (Optional)", _upiController, Icons.payments_outlined, required: false),
                  const SizedBox(height: 32),
                  _buildLicenseUpload(),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _handleRegister,
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text("Submit for Verification", style: AppTextStyles.button),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                      child: RichText(
                        text: TextSpan(
                          text: "Already a registered institution? ",
                          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
                          children: [
                            const TextSpan(
                              text: "Login Here",
                              style: TextStyle(
                                color: AppColors.primaryGold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(title, style: AppTextStyles.label.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {bool isPasswordField = false, int maxLines = 1, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: isPasswordField ? _obscurePassword : false,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primaryGold),
          suffixIcon: isPasswordField 
            ? IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
          alignLabelWithHint: true,
        ),
        validator: (val) => required && val!.isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _buildLicenseUpload() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_upload_outlined, size: 40, color: AppColors.primaryGold.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(_licenseFile == null ? "Upload Hospital Registration/License" : _licenseFile!.path.split('/').last, 
            style: AppTextStyles.bodyMd, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _pickLicense,
            child: const Text("Select File (PDF/Image)"),
          ),
        ],
      ),
    ).animate().fadeIn();
  }
}
