import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/api_constants.dart';
import '../../services/donation_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../services/auth_service.dart';
import '../../models/donation_history_model.dart';
import '../../models/user_model.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/donation/payment_failed_dialog.dart';
import '../../core/widgets/hover_card.dart';
import 'payment_success_screen.dart';

class GeneralPoolDonationScreen extends StatefulWidget {
  const GeneralPoolDonationScreen({super.key});

  @override
  State<GeneralPoolDonationScreen> createState() => _GeneralPoolDonationScreenState();
}

class _GeneralPoolDonationScreenState extends State<GeneralPoolDonationScreen> {
  late Razorpay razorpay;
  final DonationService donationService = DonationService();
  final TextEditingController amountController = TextEditingController(text: "5000");
  bool loading = false;
  int selectedAmount = 5000;
  String? lastOrderId;

  @override
  void initState() {
    super.initState();
    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    final String reason = response.message ?? "Payment unsuccessful.";
    final int? code = response.code;

    if (lastOrderId != null) {
      String status = (code == 2) ? "CANCELLED" : "FAILED";
      await donationService.paymentFailed(
        orderId: lastOrderId!,
        reason: reason,
        status: status
      );
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PaymentFailedDialog(
          reason: reason,
          onRetry: () {
            Navigator.pop(context);
            _pay();
          },
          onCancel: () {
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    razorpay.clear();
    amountController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = double.tryParse(amountController.text);
    if (amount == null || amount <= 0) return;

    setState(() => loading = true);
    try {
      final order = await donationService.createOrder(amount: amount, emergencyId: null); // null means POOL
      lastOrderId = order["id"];
      
      final options = {
        "key": ApiConstants.razorpayKey,
        "amount": order["amount"],
        "order_id": order["id"],
        "name": "MedAidConnect Global Pool",
        "description": "Platform Support Donation",
        "prefill": {"contact": "", "email": ""},
      };
      razorpay.open(options);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      setState(() => loading = true);
      final donation = await donationService.verifyPayment(
        orderId: response.orderId ?? "",
        paymentId: response.paymentId ?? "",
        signature: response.signature ?? "",
        amount: double.parse(amountController.text),
        emergencyId: null, // POOL
      );
      
      UserModel? user;
      try {
        user = await AuthService().getProfile();
      } catch (e) {
        debugPrint("SuccessScreen: Profile load error: $e");
      }

      DashboardRefreshService.notifyDonationSuccess();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentSuccessScreen(
            amount: double.parse(amountController.text),
            transactionId: response.paymentId ?? "N/A",
            donation: donation,
            user: user,
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text("Support the Pool", style: AppTextStyles.h3)),
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 40),
                    _buildAmountInput(),
                    const SizedBox(height: 32),
                    _buildPresets(),
                    const SizedBox(height: 48),
                    _buildDonateButton(),
                  ],
                ),
              ),
            ),
          ),
          if (loading) const LoadingOverlay(title: "Finalizing Support..."),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
      child: Column(
        children: [
          const Icon(Icons.shield_rounded, color: AppColors.primaryGold, size: 48),
          const SizedBox(height: 16),
          Text("Medical Emergency Pool", style: AppTextStyles.h2),
          const SizedBox(height: 8),
          Text(
            "Your donation goes into a verified global fund. Platform admins allocate these funds instantly to the most critical, life-threatening cases.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      children: [
        const Text("Enter Contribution Amount", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("₹", style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primaryGold)),
            const SizedBox(width: 12),
            SizedBox(
              width: 200,
              child: TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(border: InputBorder.none, hintText: "0"),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPresets() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [1000, 2000, 5000, 10000].map((amt) {
        bool sel = selectedAmount == amt;
        return HoverCard(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() {
            selectedAmount = amt;
            amountController.text = amt.toString();
          }),
          backgroundColor: sel ? AppColors.primaryGold : Colors.white,
          hoverBorderColor: AppColors.primaryGold,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text(
            "₹$amt",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: sel ? Colors.white : AppColors.textPrimary,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDonateButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: _pay,
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGold),
        child: Text("Contribute to Pool", style: AppTextStyles.button),
      ),
    );
  }
}
