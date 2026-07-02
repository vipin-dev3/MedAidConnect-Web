import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/hospital_service.dart';

class EmergencySettlementScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const EmergencySettlementScreen({super.key, required this.emergency});

  @override
  State<EmergencySettlementScreen> createState() => _EmergencySettlementScreenState();
}

class _EmergencySettlementScreenState extends State<EmergencySettlementScreen> {
  final HospitalService _service = HospitalService();
  final _formKey = GlobalKey<FormState>();
  final _summaryController = TextEditingController();
  final _expensesController = TextEditingController(text: "0");
  bool _submitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await _service.settleEmergency(
        id: widget.emergency.id,
        summary: _summaryController.text,
        extraExpenses: double.parse(_expensesController.text),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Case settled and donors notified! ❤️"), backgroundColor: AppColors.success),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Settlement Failed: $e"), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Case Settlement", style: AppTextStyles.h3),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Complete Treatment Recovery", style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Text("Provide a summary of the recovery and final expenses to notify donors.", style: AppTextStyles.bodySm),
              const SizedBox(height: 32),
              _buildLabel("Treatment Summary"),
              TextFormField(
                controller: _summaryController,
                maxLines: 5,
                decoration: _inputDeco("Describe the treatment outcome..."),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 24),
              _buildLabel("Final Extra Expenses (Optional)"),
              TextFormField(
                controller: _expensesController,
                keyboardType: TextInputType.number,
                decoration: _inputDeco("₹ 0.00"),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGold),
                  child: _submitting 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("Finalize & Notify Donors", style: AppTextStyles.button),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
  );

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
  );
}
