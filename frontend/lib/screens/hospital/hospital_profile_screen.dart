import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/hospital_model.dart';
import '../../services/hospital_service.dart';
import '../../services/auth_service.dart';
import '../profile/feedback_screen.dart';

class HospitalProfileScreen extends StatefulWidget {
  const HospitalProfileScreen({super.key});

  @override
  State<HospitalProfileScreen> createState() => _HospitalProfileScreenState();
}

class _HospitalProfileScreenState extends State<HospitalProfileScreen> {
  final HospitalService _hospitalService = HospitalService();
  late Future<HospitalModel> _profile;
  final NumberFormat _fmt = NumberFormat.currency(symbol: '₹', locale: 'en_IN', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _profile = _hospitalService.getHospitalProfile();
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Hospital Profile", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<HospitalModel>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error loading profile", style: AppTextStyles.bodyMd));
          }

          final hospital = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildProfileHeader(hospital),
                const SizedBox(height: 32),
                _buildFinancialSummary(hospital),
                const SizedBox(height: 32),
                _buildSectionTitle("Institutional Info"),
                _buildInfoCard(hospital),
                const SizedBox(height: 32),
                if (hospital.bankAccount != null) ...[
                  _buildSectionTitle("Settlement Account"),
                  _buildBankCard(hospital.bankAccount!),
                  const SizedBox(height: 32),
                ],
                _buildVerificationBadge(hospital.verified),
                const SizedBox(height: 32),
                _buildFeedbackTile(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(HospitalModel hospital) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primaryGold, width: 3)),
          child: const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(Icons.local_hospital_rounded, color: AppColors.primaryGold, size: 50),
          ),
        ),
        const SizedBox(height: 16),
        Text(hospital.name, style: AppTextStyles.h2, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text("Registration: ${hospital.registrationNumber}", style: AppTextStyles.bodySm),
      ],
    ).animate().fadeIn().scale();
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 16),
        child: Text(
          title.toUpperCase(),
          style: AppTextStyles.label.copyWith(letterSpacing: 1.5, fontSize: 10),
        ),
      ),
    );
  }

  Widget _buildFinancialSummary(HospitalModel hospital) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: AppColors.primaryGold.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("TOTAL FUNDS RECEIVED", style: AppTextStyles.label.copyWith(color: Colors.white70, fontSize: 10)),
              const Icon(Icons.account_balance_wallet_rounded, color: Colors.white70, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _fmt.format(hospital.totalReceived),
            style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            "Disbursed via MedAidConnect Network",
            style: AppTextStyles.bodySm.copyWith(color: Colors.white60, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 100)).moveY(begin: 20, end: 0);
  }

  Widget _buildBankCard(HospitalBankAccountModel bank) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.account_balance_rounded, "Bank Name", bank.bankName),
          const Divider(height: 32),
          _buildInfoRow(Icons.numbers_rounded, "Account Number", bank.accountNumber),
          const Divider(height: 32),
          _buildInfoRow(Icons.verified_user_outlined, "IFSC Code", bank.ifscCode),
          if (bank.upiId.isNotEmpty) ...[
            const Divider(height: 32),
            _buildInfoRow(Icons.qr_code_rounded, "UPI ID", bank.upiId),
          ],
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 300)).moveY(begin: 20, end: 0);
  }

  Widget _buildInfoCard(HospitalModel hospital) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.email_outlined, "Contact Email", hospital.contactEmail),
          const Divider(height: 32),
          _buildInfoRow(Icons.phone_outlined, "Phone Number", hospital.contactPhone),
          const Divider(height: 32),
          _buildInfoRow(Icons.location_on_outlined, "Address", hospital.address),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200)).moveY(begin: 20, end: 0);
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGold.withOpacity(0.6)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.bodySm),
              Text(value, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationBadge(bool verified) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (verified ? AppColors.success : AppColors.warning).withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: (verified ? AppColors.success : AppColors.warning).withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(verified ? Icons.verified_rounded : Icons.pending_rounded, color: verified ? AppColors.success : AppColors.warning),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              verified ? "This hospital is officially verified by MedAidConnect." : "Verification pending. AI review in progress.",
              style: AppTextStyles.bodySm.copyWith(color: verified ? AppColors.success : AppColors.warning, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 400));
  }

  Widget _buildFeedbackTile() {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen())),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryGold.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.feedback_rounded, color: AppColors.primaryGold, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Institution Feedback", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                  Text("Share suggestions or request profile changes", style: AppTextStyles.bodySm),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
