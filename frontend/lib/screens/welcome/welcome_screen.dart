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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // 1. Premium Gold & White Logo
              _buildLogo(),
              
              const SizedBox(height: 16),
              
              Text(
                "MedAidConnect",
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGold,
                  letterSpacing: -0.5,
                ),
              ).animate().fadeIn(duration: 800.ms).moveY(begin: 10, end: 0),
              
              const SizedBox(height: 8),
              
              Text(
                "Pooling Humanity For Emergency Healthcare",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 60),

              // 2. Hospital Transparency Features (from 3rd photo)
              _buildTransparencyFeatures(),

              const Spacer(),

              // Get Started Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 4,
                    shadowColor: AppColors.primaryGold.withOpacity(0.3),
                  ),
                  child: Text("Get Started", style: AppTextStyles.button),
                ),
              ).animate().fadeIn(delay: 1000.ms).moveY(begin: 20, end: 0),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGold.withOpacity(0.1),
            blurRadius: 30,
            spreadRadius: 10,
          ),
        ],
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.1), width: 1),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.volunteer_activism_rounded,
            size: 80,
            color: AppColors.primaryGold,
          ),
          // Subtle glow effect
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryGold.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().scale(duration: 800.ms, curve: Curves.elasticOut);
  }

  Widget _buildTransparencyFeatures() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _featureRow(Icons.sync_rounded, "Real-time Pool Updates", 0),
          const SizedBox(height: 20),
          _featureRow(Icons.local_hospital_rounded, "Verified Hospitals", 1),
          const SizedBox(height: 20),
          _featureRow(Icons.security_rounded, "Secure & Audited", 2),
          const SizedBox(height: 20),
          _featureRow(Icons.verified_user_rounded, "100% Transparency", 3),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _featureRow(IconData icon, String text, int index) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primaryGold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primaryGold, size: 20),
        ),
        const SizedBox(width: 16),
        Text(
          text,
          style: AppTextStyles.bodyMd.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ).animate().fadeIn(delay: (700 + (index * 100)).ms).moveX(begin: 10, end: 0);
  }
}
