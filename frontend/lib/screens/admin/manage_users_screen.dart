import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final AdminService _adminService = AdminService();
  late Future<List<Map<String, dynamic>>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _adminService.getAllUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Platform Users", style: AppTextStyles.h3),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list_rounded), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final users = snapshot.data ?? [];

          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: users.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildUserTile(users[index], index),
          );
        },
      ),
    );
  }

  Widget _buildUserTile(Map<String, dynamic> u, int index) {
    final String username = u['username']?.toString() ?? "User";
    final String role = u['role']?.toString() ?? "N/A";
    final String donated = u['donated']?.toString() ?? "₹0";
    final String status = u['status']?.toString() ?? (u['is_verified'] == true ? "Verified" : "Active");
    final String initial = username.isNotEmpty ? username[0].toUpperCase() : "U";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1),
            child: Text(initial, style: const TextStyle(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                Text(role, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary, fontSize: 10)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(donated, style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold, color: AppColors.darkGold)),
              Text(status, style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: AppColors.success)),
            ],
          ),
          const SizedBox(width: 12),
          const Icon(Icons.more_vert_rounded, color: AppColors.textMuted, size: 20),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveX(begin: 10, end: 0);
  }
}
