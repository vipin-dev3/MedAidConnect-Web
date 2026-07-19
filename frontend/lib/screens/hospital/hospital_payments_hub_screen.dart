import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/hospital_service.dart';

class HospitalPaymentsHubScreen extends StatefulWidget {
  const HospitalPaymentsHubScreen({super.key});

  @override
  State<HospitalPaymentsHubScreen> createState() => _HospitalPaymentsHubScreenState();
}

class _HospitalPaymentsHubScreenState extends State<HospitalPaymentsHubScreen> {
  final HospitalService _service = HospitalService();
  late Future<List<Map<String, dynamic>>> _payments;

  @override
  void initState() {
    super.initState();
    _payments = _service.getReceivedPayments();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '₹', locale: 'en_IN');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Payments Hub", style: AppTextStyles.h3),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _payments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading payments: ${snapshot.error}"));
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text("No fund releases received yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final p = list[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.black.withValues(alpha: 0.03)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.success, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['patient'] ?? "Unknown Case", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              Text(p['date'] ?? "", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: (p['type'] == "DIRECT_DONATION" ? Colors.blue : Colors.purple).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  p['type'] == "DIRECT_DONATION" ? "DIRECT" : "POOL RELEASE",
                                  style: TextStyle(
                                    fontSize: 8, 
                                    fontWeight: FontWeight.bold,
                                    color: p['type'] == "DIRECT_DONATION" ? Colors.blue : Colors.purple,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(fmt.format(p['amount']), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
                        Text(p['blockchain_hash']?.toString().substring(0, 8) ?? "In-Transit", style: const TextStyle(fontSize: 8, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
