import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../main/main_navigation_screen.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final double amount;
  final String transactionId;

  const PaymentSuccessScreen({
    super.key,
    required this.amount,
    required this.transactionId,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              maxBlastForce: 15,
              minBlastForce: 5,
              emissionFrequency: 0.1,
              numberOfParticles: 30,
              gravity: 0.1,
              shouldLoop: false,
              colors: const [
                AppColors.primaryGold,
                AppColors.darkGold,
                AppColors.accentGold,
                Colors.green,
                Colors.blue,
              ],
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  
                  // Simplified Lottie display with robust error handling
                  SizedBox(
                    height: 180,
                    width: 180,
                    child: Lottie.network(
                      'https://assets10.lottiefiles.com/packages/lf20_awSQu9.json', // Stable Community URL
                      repeat: false,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 120,
                        width: 120,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 80,
                        ),
                      ),
                    ),
                  ).animate().scale(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                  ),

                  const SizedBox(height: 32),

                  Text(
                    "Payment Successful!",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(fontSize: 32),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 400),
                  ).moveY(
                    begin: 20, 
                    end: 0,
                    duration: const Duration(milliseconds: 400),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    "Thank you for your generosity.\nYou are truly making a difference.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 600),
                  ),

                  const SizedBox(height: 48),

                  // Receipt Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
                    ),
                    child: Column(
                      children: [
                        Text("Amount", style: AppTextStyles.bodySm),
                        const SizedBox(height: 8),
                        Text(
                          currencyFormat.format(widget.amount),
                          style: GoogleFonts.poppins(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(height: 1),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Transaction ID", style: AppTextStyles.bodySm),
                            Flexible(
                              child: Text(
                                widget.transactionId,
                                textAlign: TextAlign.right,
                                style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 800),
                  ).scale(
                    begin: const Offset(0.9, 0.9),
                    duration: const Duration(milliseconds: 400),
                  ),

                  const Spacer(),

                  // Actions
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text("View Receipt", style: AppTextStyles.button),
                    ),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 1000),
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                        (route) => false,
                      );
                    },
                    child: Text(
                      "Back to Home",
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.primaryGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 1200),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
