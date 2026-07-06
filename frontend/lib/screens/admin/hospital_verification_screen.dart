import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/hospital_model.dart';
import '../../services/admin_service.dart';

class HospitalVerificationScreen extends StatefulWidget {
  final HospitalModel hospital;

  const HospitalVerificationScreen({super.key, required this.hospital});

  @override
  State<HospitalVerificationScreen> createState() => _HospitalVerificationScreenState();
}

class _HospitalVerificationScreenState extends State<HospitalVerificationScreen> {
  final AdminService _adminService = AdminService();
  bool _processing = false;

  Future<void> _submitDecision(bool approved) async {
    setState(() => _processing = true);
    try {
      await _adminService.verifyHospital(
        widget.hospital.id,
        approved,
      );
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approved ? "Hospital Verified Successfully" : "Hospital Rejected"),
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
    final h = widget.hospital;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Institutional Audit", style: AppTextStyles.h3),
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
            _buildHospitalHero(),
            const SizedBox(height: 32),
            _buildSectionTitle("Institutional Details"),
            const SizedBox(height: 16),
            _buildInfoTile("Registration No.", h.registrationNumber, Icons.badge_rounded),
            _buildInfoTile("Official Email", h.contactEmail, Icons.email_rounded),
            _buildInfoTile("Contact Phone", h.contactPhone, Icons.phone_rounded),
            _buildInfoTile("Registered Address", h.address, Icons.location_on_rounded, isLast: true),
            const SizedBox(height: 32),
            _buildSectionTitle("Operational Evidence"),
            const SizedBox(height: 16),
            _buildLicensePlaceholder(),
            const SizedBox(height: 48),
            _buildActionButtons(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHospitalHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1),
            child: const Icon(Icons.local_hospital_rounded, color: AppColors.primaryGold, size: 40),
          ),
          const SizedBox(height: 16),
          Text(widget.hospital.name, style: AppTextStyles.h2, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          _statusChip(widget.hospital.verified),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 20, end: 0);
  }

  Widget _statusChip(bool verified) {
    final color = verified ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(
        verified ? "AUDITED & VERIFIED" : "PENDING AUDIT",
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildInfoTile(String label, String value, IconData icon, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                Text(value, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLicensePlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_rounded, color: Colors.grey, size: 48),
          SizedBox(height: 12),
          Text("Healthcare License Preview", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          Text("View official government accreditation", style: TextStyle(color: Colors.grey, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (widget.hospital.verified) {
       return Center(
         child: Text("Institution already verified", style: AppTextStyles.bodyMd.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
       );
    }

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
            child: const Text("Reject Registration"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _processing ? null : () => _submitDecision(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              elevation: 8,
            ),
            child: _processing 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Text("Approve Institution"),
          ),
        ),
      ],
    );
  }
}
