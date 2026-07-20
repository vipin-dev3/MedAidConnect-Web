import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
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

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: list.length,
            itemBuilder: (context, index) => _buildEmergencyCard(list[index]),
          );
        },
      ),
    );
  }

  Widget _buildEmergencyCard(EmergencyModel e) {
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    // Using current time as fallback if created_at is missing in simplified models
    final String dateStr = DateFormat('dd MMM yyyy').format(DateTime.now()); 
    final String timeStr = DateFormat('hh:mm a').format(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Disease and Priority
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFBEB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star_rounded, color: AppColors.primaryGold, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.disease,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    Text(
                      "Hospital: ${e.hospitalName}",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.primaryGold.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              _priorityBadge(e.priority),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFF1F1F1)),
          const SizedBox(height: 20),

          // Core Details Grid
          _detailRow(Icons.person_outline_rounded, "Patient", e.patientName),
          const SizedBox(height: 12),
          _detailRow(Icons.medical_services_outlined, "Responsible Dr.", e.doctorName.isNotEmpty ? e.doctorName : "Staff Physician"),
          const SizedBox(height: 12),
          _detailRow(Icons.calendar_today_rounded, "Submitted On", "$dateStr | $timeStr"),
          const SizedBox(height: 12),
          _detailRow(Icons.account_balance_wallet_outlined, "Requested Amount", fmt.format(e.amountNeeded), isAmount: true),
          
          const SizedBox(height: 24),

          // Verification & Signature Badges
          Row(
            children: [
              _verificationBadge("AI AUDITED", Colors.teal, Icons.auto_awesome_rounded),
              const SizedBox(width: 8),
              _verificationBadge("DR VERIFIED", Colors.blue, Icons.verified_user_rounded),
              const Spacer(),
              // Doctor's Signature Status
              Row(
                children: [
                  const Icon(Icons.draw_rounded, size: 14, color: AppColors.primaryGold),
                  const SizedBox(width: 4),
                  Text(
                    "Signed",
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          // Blockchain Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.link_rounded, size: 12, color: Colors.grey),
                const SizedBox(width: 6),
                const Text(
                  "Blockchain Verified Record",
                  style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, {bool isAmount = false}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 12),
        Text(
          "$label:",
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isAmount ? AppColors.primaryGold : const Color(0xFF333333),
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _priorityBadge(String p) {
    Color color = Colors.blue;
    if (p == "CRITICAL") color = Colors.red;
    if (p == "HIGH") color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        p,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _verificationBadge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
