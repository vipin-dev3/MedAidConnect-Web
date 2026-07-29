import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/api_constants.dart';
import '../../models/emergency_model.dart';
import '../../services/donation_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../services/auth_service.dart';
import '../../models/donation_history_model.dart';
import '../../models/user_model.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/donation/payment_failed_dialog.dart';
import 'payment_success_screen.dart';

class DonationScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const DonationScreen({super.key, required this.emergency});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  late Razorpay razorpay;
  final DonationService donationService = DonationService();
  final TextEditingController amountController = TextEditingController(text: "1000");
  bool loading = false;
  int selectedAmount = 1000;
  String selectedMethod = "Razorpay";
  String? lastOrderId;

  final List<int> presetAmounts = [500, 1000, 2000, 5000];

  @override
  void initState() {
    super.initState();
    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    razorpay.clear();
    amountController.dispose();
    super.dispose();
  }

  Future<void> createOrderAndPay() async {
    final amount = double.tryParse(amountController.text);
    if (amount == null || amount <= 0) return;

    try {
      setState(() => loading = true);
      final order = await donationService.createOrder(amount: amount, emergencyId: widget.emergency.id);
      lastOrderId = order["id"];
      
      final options = {
        "key": ApiConstants.razorpayKey,
        "amount": order["amount"],
        "order_id": order["id"],
        "name": "MedAidConnect",
        "description": "Medical Donation",
        "theme": {"color": "#D4AF37"},
        "prefill": {"contact": "", "email": ""},
      };
      razorpay.open(options);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger));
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
        emergencyId: widget.emergency.id,
      );
      
      UserModel? user;
      try {
        user = await AuthService().getProfile();
      } catch (e) {
        debugPrint("SuccessScreen: Profile load error: $e");
      }

      DashboardRefreshService.notifyDonationSuccess();
      _showSuccessScreen(response.paymentId ?? "N/A", donation, user);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    final String reason = response.message ?? "Payment was unsuccessful. Please try again.";
    final int? code = response.code;
    
    debugPrint("Razorpay Error: Code: $code, Message: $reason, Metadata: ${response.error}");

    if (lastOrderId != null) {
      String status = "FAILED";
      // Razorpay code 2 is user cancelled/closed
      if (code == 2) status = "CANCELLED";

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
            createOrderAndPay();
          },
          onCancel: () {
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.walletName ?? "External Wallet")));
  }

  void _showSuccessScreen(String transactionId, DonationHistoryModel donation, UserModel? user) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentSuccessScreen(
          amount: double.tryParse(amountController.text) ?? 0,
          transactionId: transactionId,
          donation: donation,
          user: user,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Donate", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAmountInput(),
                const SizedBox(height: 32),
                _buildPresetChips(),
                const SizedBox(height: 40),
                Text("Select Payment Method", style: AppTextStyles.h3),
                const SizedBox(height: 16),
                _buildPaymentMethodList(),
                const SizedBox(height: 48),
                _buildProceedButton(),
              ],
            ),
          ),
          if (loading) const LoadingOverlay(title: "Processing..."),
        ],
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Enter Amount", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Row(
          children: [
            Text("₹", style: GoogleFonts.poppins(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primaryGold)),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (val) {
                  setState(() => selectedAmount = int.tryParse(val) ?? 0);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPresetChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: presetAmounts.map((amt) {
        final isSelected = selectedAmount == amt;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedAmount = amt;
              amountController.text = amt.toString();
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryGold.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? AppColors.primaryGold : Colors.black.withOpacity(0.05)),
            ),
            child: Text(
              "₹$amt",
              style: AppTextStyles.bodyMd.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primaryGold : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentMethodList() {
    final methods = [
      {'name': 'Razorpay', 'icon': Icons.payment_rounded, 'desc': 'Cards, UPI, Netbanking'},
      {'name': 'UPI', 'icon': Icons.account_balance_wallet_outlined, 'desc': 'Google Pay, PhonePe'},
      {'name': 'Net Banking', 'icon': Icons.account_balance_outlined, 'desc': 'All Indian Banks'},
      {'name': 'Wallets', 'icon': Icons.wallet_rounded, 'desc': 'Paytm, Mobikwik'},
    ];

    return Column(
      children: methods.map((m) {
        final isSelected = selectedMethod == m['name'];
        return GestureDetector(
          onTap: () => setState(() => selectedMethod = m['name'] as String),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? AppColors.primaryGold : Colors.black.withOpacity(0.04)),
              boxShadow: isSelected ? [BoxShadow(color: AppColors.primaryGold.withOpacity(0.1), blurRadius: 10)] : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.08), shape: BoxShape.circle),
                  child: Icon(m['icon'] as IconData, color: AppColors.primaryGold, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m['name'] as String, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                      Text(m['desc'] as String, style: AppTextStyles.bodySm),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isSelected ? AppColors.primaryGold : AppColors.textHint),
              ],
            ),
          ).animate(target: isSelected ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.02, 1.02)),
        );
      }).toList(),
    );
  }

  Widget _buildProceedButton() {
    return ElevatedButton(
      onPressed: createOrderAndPay,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGold,
        shadowColor: AppColors.primaryGold.withOpacity(0.4),
        elevation: 10,
      ),
      child: Text("Proceed to Pay ₹${NumberFormat('#,##,###').format(selectedAmount)}"),
    ).animate().shimmer(
      delay: const Duration(seconds: 1),
      duration: const Duration(milliseconds: 1500),
    );
  }
}
