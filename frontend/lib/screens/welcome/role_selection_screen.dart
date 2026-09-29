import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/hover_card.dart';
import '../auth/login_screen.dart';
import '../auth/register_donor_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_rounded, color: AppColors.primaryGold, size: 40),
                  ).animate().scale(),
                  const SizedBox(height: 32),
                  Text("Join the mission", style: AppTextStyles.h1),
                  const SizedBox(height: 6),
                  Text("Choose your role to get started", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 40),
                  _roleCard(context, "Donor", "Empower lives through generosity", Icons.volunteer_activism_rounded, 0),
                  const SizedBox(height: 16),
                  _roleCard(context, "Hospital", "Manage emergency cases and transparency", Icons.local_hospital_rounded, 1),
                  const SizedBox(height: 16),
                  _roleCard(context, "Reviewer", "Audit medical records and ensure integrity", Icons.fact_check_rounded, 2),
                  const SizedBox(height: 48),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: Text(
                        "Are you a Platform Admin?",
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.primaryGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleCard(BuildContext context, String title, String subtitle, IconData icon, int index) {
    return HoverCard(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(20),
      onTap: () {
        Widget destination;
        if (title == "Donor") {
          destination = const RegisterDonorScreen();
        } else {
          // Both Hospital and Reviewer start at Login
          destination = const LoginScreen();
        }
        Navigator.push(context, MaterialPageRoute(builder: (_) => destination));
      },
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primaryGold, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).moveY(begin: 10, end: 0);
  }
}
