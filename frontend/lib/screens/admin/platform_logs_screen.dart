import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_service.dart';

class PlatformLogsScreen extends StatefulWidget {
  const PlatformLogsScreen({super.key});

  @override
  State<PlatformLogsScreen> createState() => _PlatformLogsScreenState();
}

class _PlatformLogsScreenState extends State<PlatformLogsScreen> {
  final AdminService _adminService = AdminService();
  late Future<List<Map<String, dynamic>>> _logsFuture;
  String _selectedFilter = "All";

  @override
  void initState() {
    super.initState();
    _logsFuture = _adminService.getAuditLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Platform Audit Trail", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error loading audit logs", style: AppTextStyles.bodyMd));
                }

                final logs = snapshot.data ?? [];
                final filteredLogs = _selectedFilter == "All" 
                  ? logs 
                  : logs.where((l) => l['entity_type'] == _selectedFilter).toList();

                if (filteredLogs.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() => _logsFuture = _adminService.getAuditLogs());
                  },
                  color: AppColors.primaryGold,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: filteredLogs.length,
                    itemBuilder: (context, index) => _buildLogCard(filteredLogs[index], index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ["All", "Hospital", "Emergency", "Donation", "Pool"];
    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 8),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isSelected = _selectedFilter == filters[index];
          return ChoiceChip(
            label: Text(filters[index]),
            selected: isSelected,
            onSelected: (val) => setState(() => _selectedFilter = filters[index]),
            selectedColor: AppColors.primaryGold,
            checkmarkColor: Colors.white,
            labelStyle: AppTextStyles.bodySm.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: isSelected ? AppColors.primaryGold : Colors.black.withValues(alpha: 0.05)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log, int index) {
    final DateTime date = DateTime.tryParse(log['created_at'] ?? "") ?? DateTime.now();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getCategoryColor(log['entity_type']).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getCategoryIcon(log['entity_type']),
              color: _getCategoryColor(log['entity_type']),
              size: 18,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      log['action'] ?? "System Action",
                      style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      DateFormat('hh:mm a').format(date),
                      style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
                    children: [
                      const TextSpan(text: "Performed by "),
                      TextSpan(
                        text: log['actor_name'] ?? "System",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  DateFormat('dd MMM, yyyy').format(date),
                  style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveX(begin: 10, end: 0);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text("No logs for this category", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String? type) {
    switch (type) {
      case "Hospital": return Icons.local_hospital_rounded;
      case "Emergency": return Icons.emergency_rounded;
      case "Donation": return Icons.volunteer_activism_rounded;
      case "Pool": return Icons.waves_rounded;
      default: return Icons.settings_suggest_rounded;
    }
  }

  Color _getCategoryColor(String? type) {
    switch (type) {
      case "Hospital": return Colors.blue;
      case "Emergency": return Colors.redAccent;
      case "Donation": return Colors.green;
      case "Pool": return AppColors.primaryGold;
      default: return Colors.grey;
    }
  }
}
