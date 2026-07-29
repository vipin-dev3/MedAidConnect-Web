import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/donation_history_model.dart';
import '../../models/user_model.dart';
import '../../services/donor_dashboard_service.dart';
import '../main/main_navigation_screen.dart';
import '../profile/donation_receipt_screen.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final double amount;
  final String transactionId;
  final DonationHistoryModel donation;
  final UserModel? user;

  const PaymentSuccessScreen({
    super.key,
    required this.amount,
    required this.transactionId,
    required this.donation,
    this.user,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  final DonorDashboardService _service = DonorDashboardService();
  late ConfettiController _confettiController;
  bool _showMoneyAnimation = false;
  double _livePoolBalance = 0;
  bool _isLoadingBalance = true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
    _fetchLiveBalance();
  }

  Future<void> _fetchLiveBalance() async {
    try {
      final stats = await _service.getPoolStatus();
      if (mounted) {
        setState(() {
          _livePoolBalance = double.tryParse(stats['current_balance']?.toString() ?? '0') ?? 0;
          _isLoadingBalance = false;
        });

        // Start the "Adding to Pool" animation sequence after balance is loaded
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) setState(() => _showMoneyAnimation = true);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingBalance = false);
    }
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
          // Confetti Layer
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
                  
                  // Animation for Lottie
                  Animate(
                    effects: [
                      ScaleEffect(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.elasticOut,
                      ),
                    ],
                    child: Lottie.network(
                      'https://assets10.lottiefiles.com/packages/lf20_awSQu9.json',
                      repeat: false,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 120,
                        width: 120,
                        decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded, color: Colors.white, size: 80),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    "Payment Successful!",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(fontSize: 32),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)).moveY(begin: 20, end: 0),

                  const SizedBox(height: 48),

                  // Receipt Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9F9), // Slightly lighter for contrast
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.black.withOpacity(0.04)),
                    ),
                    child: Column(
                      children: [
                        Text("Contribution Amount", style: AppTextStyles.bodySm),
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
                  ).animate().fadeIn(delay: const Duration(milliseconds: 800)).scale(begin: const Offset(0.9, 0.9)),

                  const SizedBox(height: 32),

                  // Static Pool Update Section (Fixed the 0 issue)
                  _buildPoolCredit(currencyFormat),

                  const Spacer(),

                  // Actions
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DonationReceiptScreen(
                              donation: widget.donation,
                              user: widget.user,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                      child: Text("View Receipt", style: AppTextStyles.button),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 1000)),

                  const SizedBox(height: 12),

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
                        color: AppColors.darkGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 1200)),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // Floating Money Animation Layer
          if (_showMoneyAnimation)
            _buildMoneyFlyEffect(),
        ],
      ),
    );
  }

  Widget _buildPoolCredit(NumberFormat format) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryGold.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: AppColors.primaryGold, shape: BoxShape.circle),
            child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Added to Emergency Pool", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      format.format(widget.amount),
                      style: AppTextStyles.bodyMd.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGold,
                        fontSize: 18,
                      ),
                    ),
                    if (!_isLoadingBalance) ...[
                      const SizedBox(width: 8),
                      Text(
                        "(New Pool: ${format.format(_livePoolBalance)})",
                        style: const TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_upward_rounded, color: AppColors.success, size: 20)
              .animate(onPlay: (controller) => controller.repeat())
              .moveY(begin: 5, end: -5, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut)
              .fadeIn(),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 1200)).moveY(begin: 10, end: 0);
  }

  Widget _buildMoneyFlyEffect() {
    // This creates a set of coins flying from the receipt to the pool card
    return Stack(
      children: List.generate(5, (index) {
        return Center(
          child: Icon(
            Icons.circle,
            color: AppColors.accentGold.withOpacity(0.8),
            size: 15,
          )
          .animate()
          .fadeOut(delay: Duration(milliseconds: 200 * index))
          .move(
            begin: const Offset(0, 0),
            end: const Offset(0, 150), // Flying downwards towards the pool card
            duration: const Duration(milliseconds: 800),
            delay: Duration(milliseconds: 100 * index),
            curve: Curves.easeInBack,
          )
          .scale(begin: const Offset(1, 1), end: const Offset(0.5, 0.5)),
        );
      }),
    );
  }
}
