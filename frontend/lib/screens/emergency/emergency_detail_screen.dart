import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../donation/donation_screen.dart';

class EmergencyDetailScreen extends StatelessWidget {
  final EmergencyModel emergency;

  const EmergencyDetailScreen({
    super.key,
    required this.emergency,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final double needed = double.tryParse(emergency.amountNeeded) ?? 0;
    final double raised = double.tryParse(emergency.amountRaised) ?? 0;
    final double remaining = (needed - raised).clamp(0, needed);
    final double progress = needed == 0 ? 0.0 : (raised / needed).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPatientHeroCard(),
                  const SizedBox(height: 32),
                  _buildFundingProgress(currencyFormat, raised, needed, remaining, progress),
                  const SizedBox(height: 32),
                  _buildSectionTitle("Patient Story"),
                  const SizedBox(height: 12),
                  _buildDescriptionCard(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("Medical Verification"),
                  const SizedBox(height: 12),
                  _buildVerificationCard(),
                  const SizedBox(height: 40),
                  _buildDonateButton(context, currencyFormat, remaining),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 0,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text("Emergency Case", style: AppTextStyles.h3),
      centerTitle: true,
    );
  }

  Widget _buildPatientHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_outline_rounded, color: AppColors.primaryGold, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            emergency.patientName,
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            emergency.disease,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(emergency.hospital, style: AppTextStyles.bodySm),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 20, end: 0);
  }

  Widget _buildFundingProgress(
      NumberFormat fmt, double raised, double needed, double remaining, double progress) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Funding Goal", style: AppTextStyles.bodySm),
              Text("${(progress * 100).toInt()}%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFF3F4F6),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGold),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildAmountInfo("Raised", fmt.format(raised), AppColors.success),
              const Spacer(),
              _buildAmountInfo("Goal", fmt.format(needed), AppColors.darkGold),
              const Spacer(),
              _buildAmountInfo("Remaining", fmt.format(remaining), AppColors.danger),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 200));
  }

  Widget _buildAmountInfo(String label, String amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
        const SizedBox(height: 4),
        Text(amount, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Text(
        emergency.description,
        style: AppTextStyles.bodyMd.copyWith(height: 1.6, color: AppColors.textSecondary),
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 400));
  }

  Widget _buildVerificationCard() {
    if (!emergency.isAiVerified) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: AppColors.warning, shape: BoxShape.circle),
              child: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("AI Verification Pending", style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold, color: AppColors.warning)),
                  const SizedBox(height: 2),
                  Text("Medical documents are currently being analyzed by our AI engine.", style: AppTextStyles.bodySm),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
            child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("AI Verified Documents (${emergency.verificationScore}%)",
                    style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold, color: AppColors.success)),
                const SizedBox(height: 2),
                Text("Medical reports and hospital records have been successfully validated.", style: AppTextStyles.bodySm),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 600));
  }

  Widget _buildDonateButton(BuildContext context, NumberFormat fmt, double remaining) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: remaining <= 0 ? null : () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DonationScreen(emergency: emergency),
            ),
          );
          if (result == true) {
            if (context.mounted) {
              Navigator.pop(context, true);
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          elevation: 8,
          shadowColor: AppColors.primaryGold.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(
          remaining <= 0 ? "Goal Reached! ❤️" : "Donate to Save Life",
          style: AppTextStyles.button.copyWith(fontSize: 18),
        ),
      ),
    ).animate().shimmer(
      delay: const Duration(seconds: 1),
      duration: const Duration(milliseconds: 1500),
    );
  }
}
