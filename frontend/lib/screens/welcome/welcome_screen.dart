import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'role_selection_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Gradient Glow
          Positioned(
            top: -150,
            left: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryGold.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  
                  // 1. Premium Gold & White Logo (Standardized)
                  _buildStandardLogo(),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    "MedAidConnect",
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGold,
                      letterSpacing: -0.5,
                    ),
                  ).animate().fadeIn(duration: const Duration(milliseconds: 800)).moveY(begin: 10, end: 0),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    "Pooling Humanity For Emergency Healthcare",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)),

                  const SizedBox(height: 60),

                  // 2. Hospital Transparency Features (The "Third Photo" features)
                  _buildTransparencyFeatureList(),

                  const SizedBox(height: 60),

                  // Get Started Button
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        elevation: 4,
                        shadowColor: AppColors.primaryGold.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: Text("Get Started", style: AppTextStyles.button.copyWith(fontSize: 18)),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 1000)).moveY(begin: 20, end: 0),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardLogo() {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGold.withValues(alpha: 0.15),
            blurRadius: 40,
            spreadRadius: 5,
          )
        ],
        border: Border.all(color: AppColors.primaryGold.withValues(alpha: 0.1), width: 1.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.volunteer_activism_rounded,
            size: 70,
            color: AppColors.primaryGold,
          ),
          // Subtle outer ring
          Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryGold.withValues(alpha: 0.05), width: 8),
            ),
          ),
        ],
      ),
    ).animate().scale(duration: const Duration(milliseconds: 800), curve: Curves.elasticOut);
  }

  Widget _buildTransparencyFeatureList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withValues(alpha: 0.03)),
      ),
      child: Column(
        children: [
          _featureRow(Icons.sync_rounded, "Real-time Pool Updates"),
          const SizedBox(height: 20),
          _featureRow(Icons.local_hospital_rounded, "Verified Hospitals"),
          const SizedBox(height: 20),
          _featureRow(Icons.security_rounded, "Secure & Audited"),
          const SizedBox(height: 20),
          _featureRow(Icons.verified_user_rounded, "100% Transparency"),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 600)).slideY(begin: 0.1, end: 0);
  }

  Widget _featureRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)],
          ),
          child: Icon(icon, color: AppColors.primaryGold, size: 20),
        ),
        const SizedBox(width: 20),
        Text(
          text,
          style: AppTextStyles.bodyMd.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
