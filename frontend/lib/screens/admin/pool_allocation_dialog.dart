import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';

class PoolAllocationDialog extends StatefulWidget {
  final EmergencyModel emergency;
  final double poolBalance;

  const PoolAllocationDialog({
    super.key, 
    required this.emergency,
    required this.poolBalance,
  });

  @override
  State<PoolAllocationDialog> createState() => _PoolAllocationDialogState();
}

class _PoolAllocationDialogState extends State<PoolAllocationDialog> {
  final TextEditingController _amountController = TextEditingController();
  final AdminService _adminService = AdminService();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _allocate() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = "Please enter a valid amount");
      return;
    }

    if (amount > widget.poolBalance) {
      setState(() => _error = "Insufficient pool balance");
      return;
    }

    final remainingNeeded = widget.emergency.amountNeeded - widget.emergency.amountRaised;
    if (amount > remainingNeeded) {
      setState(() => _error = "Amount exceeds remaining requirement (₹${remainingNeeded.toInt()})");
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final success = await _adminService.allocatePoolFunds(
        widget.emergency.id, 
        amount
      );
      if (success && mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Funds allocated successfully! Transaction recorded on blockchain.")),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final remaining = widget.emergency.amountNeeded - widget.emergency.amountRaised;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryGold, size: 20),
                ),
                const SizedBox(width: 12),
                Text("Allocate Pool Funds", style: AppTextStyles.h3),
              ],
            ),
            const SizedBox(height: 16),
            _infoRow("Patient", widget.emergency.patientName),
            _infoRow("Hospital", widget.emergency.hospitalName),
            _infoRow("Required", fmt.format(widget.emergency.amountNeeded)),
            _infoRow("Remaining", fmt.format(remaining), color: AppColors.primaryGold),
            const Divider(height: 32),
            Text("Pool Balance: ${fmt.format(widget.poolBalance)}", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Allocation Amount",
                prefixText: "₹ ",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _allocate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGold,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _isSubmitting 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Allocate", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
