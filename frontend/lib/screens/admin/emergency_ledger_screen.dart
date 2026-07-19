import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/admin_service.dart';

class EmergencyLedgerScreen extends StatefulWidget {
  const EmergencyLedgerScreen({super.key});

  @override
  State<EmergencyLedgerScreen> createState() => _EmergencyLedgerScreenState();
}

class _EmergencyLedgerScreenState extends State<EmergencyLedgerScreen> {
  final AdminService _service = AdminService();
  late Future<List<EmergencyModel>> _ledgerData;

  @override
  void initState() {
    super.initState();
    _ledgerData = _service.getAllEmergencies();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Global Emergency Ledger", style: AppTextStyles.h3),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<EmergencyModel>>(
        future: _ledgerData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading ledger: ${snapshot.error}"));
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text("No emergency requests found."));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.primaryGold.withOpacity(0.05)),
                dataRowMinHeight: 70,
                dataRowMaxHeight: 80,
                columns: const [
                  DataColumn(label: Text("Patient", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Disease", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Hospital", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Doctor", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Goal", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Raised", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Status", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: list.map((e) {
                  return DataRow(cells: [
                    DataCell(Text(e.patientName, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(e.disease, style: const TextStyle(fontSize: 12))),
                    DataCell(
                      SizedBox(
                        width: 150,
                        child: Text(e.hospitalName, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    DataCell(
                      Text(e.doctorName.isNotEmpty ? e.doctorName : "Auto-Verified", 
                        style: TextStyle(fontSize: 12, color: e.doctorName.isEmpty ? Colors.grey : Colors.black87)),
                    ),
                    DataCell(Text(currencyFormat.format(e.amountNeeded), style: const TextStyle(fontSize: 12))),
                    DataCell(Text(currencyFormat.format(e.amountRaised), style: const TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.bold))),
                    DataCell(_statusBadge(e.status)),
                  ]);
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color = Colors.orange;
    if (status == "APPROVED") color = Colors.green;
    if (status == "CLOSED") color = Colors.blue;
    if (status == "REJECTED") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }
}
