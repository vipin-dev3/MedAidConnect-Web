import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/hover_card.dart';
import 'role_selection_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 880;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Gradient Glow 1 (Top Left)
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryGold.withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Background Gradient Glow 2 (Bottom Right)
          Positioned(
            bottom: -150,
            right: -150,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryGold.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: isDesktop
                  ? _buildDesktopLayout(context)
                  : _buildMobileLayout(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1120),
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Hero & CTA
          Expanded(
            flex: 6,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStandardLogo(),
                const SizedBox(height: 28),
                Text(
                  "MedAidConnect",
                  style: GoogleFonts.poppins(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGold,
                    letterSpacing: -1,
                    height: 1.1,
                  ),
                ).animate().fadeIn(duration: const Duration(milliseconds: 700)).moveY(begin: 12, end: 0),
                const SizedBox(height: 16),
                Text(
                  "Pooling Humanity For Emergency Healthcare",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ).animate().fadeIn(delay: const Duration(milliseconds: 200)),
                const SizedBox(height: 12),
                Text(
                  "A zero-misuse transparent healthcare network uniting verified hospitals, audited patient cases, and generous donors worldwide.",
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ).animate().fadeIn(delay: const Duration(milliseconds: 350)),
                const SizedBox(height: 36),
                Row(
                  children: [
                    SizedBox(
                      height: 58,
                      width: 220,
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
                          shadowColor: AppColors.primaryGold.withOpacity(0.35),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Get Started", style: AppTextStyles.button.copyWith(fontSize: 16)),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 500)).moveY(begin: 15, end: 0),
                const SizedBox(height: 40),
                // Trust badges row
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    _trustPill(Icons.verified_user_rounded, "Zero Misuse Assured"),
                    _trustPill(Icons.bolt_rounded, "Instant Hospital Settlement"),
                    _trustPill(Icons.lock_clock_rounded, "Blockchain Audited"),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 650)),
              ],
            ),
          ),
          const SizedBox(width: 60),
          // Right: Feature Card Showcase
          Expanded(
            flex: 5,
            child: _buildDesktopFeatureCard().animate().fadeIn(delay: const Duration(milliseconds: 400)).scale(begin: const Offset(0.95, 0.95)),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopFeatureCard() {
    return HoverCard(
      borderRadius: BorderRadius.circular(32),
      padding: const EdgeInsets.all(36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryGold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shield_rounded, color: AppColors.primaryGold, size: 24),
              ),
              const SizedBox(width: 14),
              Text(
                "Why MedAidConnect?",
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _featureRow(Icons.sync_rounded, "Real-time Pool Updates", "Track transparent collective fund balances dynamically"),
          const SizedBox(height: 20),
          _featureRow(Icons.local_hospital_rounded, "Verified Hospitals", "Direct disbursement to partner medical facilities"),
          const SizedBox(height: 20),
          _featureRow(Icons.security_rounded, "Secure & Audited", "Medical review boards rigorously audit diagnosis records"),
          const SizedBox(height: 20),
          _featureRow(Icons.verified_user_rounded, "100% Transparency", "Every rupee accounted for with tamper-proof audit trails"),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          children: [
            const SizedBox(height: 30),
            _buildStandardLogo(),
            const SizedBox(height: 24),
            Text(
              "MedAidConnect",
              style: GoogleFonts.poppins(
                fontSize: 36,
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
            const SizedBox(height: 48),
            _buildTransparencyFeatureList(),
            const SizedBox(height: 48),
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
                  elevation: 4,
                  shadowColor: AppColors.primaryGold.withOpacity(0.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text("Get Started", style: AppTextStyles.button.copyWith(fontSize: 17)),
              ),
            ).animate().fadeIn(delay: const Duration(milliseconds: 1000)).moveY(begin: 20, end: 0),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _trustPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryGold),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildStandardLogo() {
    return Container(
      height: 110,
      width: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGold.withOpacity(0.15),
            blurRadius: 40,
            spreadRadius: 5,
          )
        ],
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.1), width: 1.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.volunteer_activism_rounded,
            size: 60,
            color: AppColors.primaryGold,
          ),
          Container(
            height: 90,
            width: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryGold.withOpacity(0.05), width: 7),
            ),
          ),
        ],
      ),
    ).animate().scale(duration: const Duration(milliseconds: 800), curve: Curves.elasticOut);
  }

  Widget _buildTransparencyFeatureList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          _featureRow(Icons.sync_rounded, "Real-time Pool Updates"),
          const SizedBox(height: 18),
          _featureRow(Icons.local_hospital_rounded, "Verified Hospitals"),
          const SizedBox(height: 18),
          _featureRow(Icons.security_rounded, "Secure & Audited"),
          const SizedBox(height: 18),
          _featureRow(Icons.verified_user_rounded, "100% Transparency"),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 600)).slideY(begin: 0.1, end: 0);
  }

  Widget _featureRow(IconData icon, String text, [String? subtext]) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
          ),
          child: Icon(icon, color: AppColors.primaryGold, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: AppTextStyles.bodyMd.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtext != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtext,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
