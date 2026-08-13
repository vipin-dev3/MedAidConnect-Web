import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_service.dart';
import '../../models/hospital_model.dart';
import 'admin_edit_hospital_screen.dart';

class ManageHospitalsScreen extends StatefulWidget {
  const ManageHospitalsScreen({super.key});

  @override
  State<ManageHospitalsScreen> createState() => _ManageHospitalsScreenState();
}

class _ManageHospitalsScreenState extends State<ManageHospitalsScreen> {
  final AdminService _adminService = AdminService();
  late Future<List<HospitalModel>> _hospitalsFuture;

  @override
  void initState() {
    super.initState();
    _hospitalsFuture = _adminService.getAllHospitals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Manage Hospitals", style: AppTextStyles.h3),
        actions: [
          IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<HospitalModel>>(
        future: _hospitalsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final hospitals = snapshot.data ?? [];

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: hospitals.length,
            itemBuilder: (context, index) => _buildHospitalCard(hospitals[index], index),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primaryGold,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHospitalCard(HospitalModel h, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.local_hospital_rounded, color: AppColors.primaryGold),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.name, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold)),
                    Text(h.address, style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              _buildStatusBadge(h.verified),
            ],
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(flex: 2, child: _buildMiniMetric("Reg No", h.registrationNumber)),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: _buildMiniMetric("Contact", h.contactPhone)),
              TextButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AdminEditHospitalScreen(hospital: h)),
                  );
                  if (result == true) {
                    setState(() {
                      _hospitalsFuture = _adminService.getAllHospitals();
                    });
                  }
                },
                child: Text("Manage", style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).moveY(begin: 10, end: 0);
  }

  Widget _buildMiniMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label.copyWith(fontSize: 10)),
        Text(value, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _buildStatusBadge(bool verified) {
    final color = verified ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(
        verified ? "Verified" : "Pending",
        style: AppTextStyles.bodySm.copyWith(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }
}
