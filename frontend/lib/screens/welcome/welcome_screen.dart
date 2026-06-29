import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/donor_dashboard_service.dart';
import 'role_selection_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final DonorDashboardService _service = DonorDashboardService();
  double _poolBalance = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchPoolBalance();
  }

  Future<void> _fetchPoolBalance() async {
    try {
      final stats = await _service.getPoolStatus();
      if (mounted) {
        setState(() {
          _poolBalance = double.tryParse(stats['current_balance']?.toString() ?? '0') ?? 0;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              Text(
                "MedAidConnect",
                style: AppTextStyles.h1.copyWith(
                  color: AppColors.darkGold,
                  fontSize: 36,
                ),
              ).animate().fadeIn(duration: const Duration(milliseconds: 800)).moveY(begin: -20, end: 0),
              
              const SizedBox(height: 8),
              
              Text(
                "Pooling Humanity For Emergency\nHealthcare",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ).animate().fadeIn(delay: const Duration(milliseconds: 400)),

              const SizedBox(height: 60),

              // Pooled Fund Counter Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.primaryGold, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGold.withValues(alpha: 0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.add_box_rounded, color: AppColors.primaryGold, size: 48),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Pooled Fund",
                      style: AppTextStyles.bodyMd.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _loading 
                      ? const CircularProgressIndicator(color: AppColors.primaryGold)
                      : TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _poolBalance),
                          duration: const Duration(seconds: 2),
                          curve: Curves.easeOutQuart,
                          builder: (context, value, child) {
                            return Text(
                              currencyFormat.format(value),
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2ECC71), // Vibrant Green for balance
                              ),
                            );
                          },
                        ),
                  ],
                ),
              ).animate().scale(delay: const Duration(milliseconds: 600), duration: const Duration(milliseconds: 600), curve: Curves.easeOutBack),

              const Spacer(),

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
                  ),
                  child: Text("Get Started", style: AppTextStyles.button),
                ),
              ).animate().fadeIn(delay: const Duration(milliseconds: 1000)).moveY(begin: 20, end: 0),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
