import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/hover_card.dart';
import '../../models/emergency_model.dart';
import '../../services/emergency_service.dart';
import 'emergency_detail_screen.dart';

class EmergencyListScreen extends StatefulWidget {
  const EmergencyListScreen({super.key});

  @override
  State<EmergencyListScreen> createState() => _EmergencyListScreenState();
}

class _EmergencyListScreenState extends State<EmergencyListScreen> {
  final EmergencyService _service = EmergencyService();
  late Future<List<EmergencyModel>> _emergenciesFuture;
  String _selectedCategory = "All";
  final TextEditingController _searchController = TextEditingController();
  List<EmergencyModel> _allEmergencies = [];
  List<EmergencyModel> _filteredEmergencies = [];

  @override
  void initState() {
    super.initState();
    _loadEmergencies();
  }

  void _loadEmergencies() {
    _emergenciesFuture = _service.getEmergencies();
    _emergenciesFuture.then((data) {
      if (mounted) {
        setState(() {
          _allEmergencies = data;
          _applyFilters();
        });
      }
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredEmergencies = _allEmergencies.where((e) {
        final matchesSearch = e.patientName.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            e.disease.toLowerCase().contains(_searchController.text.toLowerCase());
        final matchesCategory = _selectedCategory == "All" || e.priority == _selectedCategory.toUpperCase();
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Active Emergencies", style: AppTextStyles.h3),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primaryGold),
            onPressed: _loadEmergencies,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: _filteredEmergencies.isEmpty
                ? _buildEmptyState()
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final double maxWidth = constraints.maxWidth;
                      int crossAxisCount = 1;
                      if (maxWidth >= 1100) {
                        crossAxisCount = 3;
                      } else if (maxWidth >= 720) {
                        crossAxisCount = 2;
                      }

                      if (crossAxisCount == 1) {
                        return ListView.builder(
                          padding: const EdgeInsets.all(24),
                          itemCount: _filteredEmergencies.length,
                          itemBuilder: (context, index) => _buildEmergencyCard(_filteredEmergencies[index], index),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.all(24),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 20,
                          crossAxisSpacing: 20,
                          childAspectRatio: 1.15,
                        ),
                        itemCount: _filteredEmergencies.length,
                        itemBuilder: (context, index) => _buildEmergencyCard(_filteredEmergencies[index], index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => _applyFilters(),
            decoration: InputDecoration(
              hintText: "Search patient or disease...",
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryGold),
              filled: true,
              fillColor: Colors.black.withOpacity(0.03),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ["All", "Critical", "High", "Medium", "Low"].map((cat) => _filterChip(cat)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) {
          setState(() {
            _selectedCategory = label;
            _applyFilters();
          });
        },
        selectedColor: AppColors.primaryGold,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        backgroundColor: Colors.white,
        side: BorderSide(color: isSelected ? AppColors.primaryGold : Colors.black.withOpacity(0.05)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text("No emergencies found", style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildEmergencyCard(EmergencyModel e, int index) {
    final needed = e.amountNeeded;
    final raised = e.amountRaised;
    final progress = needed == 0 ? 0.0 : (raised / needed).clamp(0.0, 1.0);

    return HoverCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EmergencyDetailScreen(emergency: e))),
      borderRadius: BorderRadius.circular(28),
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.primaryGold.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.emergency_rounded, color: AppColors.primaryGold, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.disease, style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(e.hospitalName, style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              _priorityBadge(e.priority),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            "Patient: ${e.patientName}",
            style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            e.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹ ${NumberFormat('#,##,###').format(needed)}", style: AppTextStyles.h3.copyWith(color: AppColors.darkGold)),
              Text("${(progress * 100).toInt()}%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGold),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.shield_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              const Text("Blockchain Verified", style: TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
              const Spacer(),
              if (e.isAiVerified) 
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded, size: 10, color: AppColors.success),
                      const SizedBox(width: 4),
                      const Text("AI AUDITED", style: TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.bold)),
                      if (e.doctorName.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.verified_user_rounded, size: 10, color: Colors.blue),
                        const SizedBox(width: 4),
                        const Text("DR VERIFIED", style: TextStyle(color: Colors.blue, fontSize: 8, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveY(begin: 16, end: 0);
  }

  Widget _priorityBadge(String priority) {
    Color color = Colors.grey;
    if (priority == "CRITICAL") color = AppColors.danger;
    if (priority == "HIGH") color = Colors.orange;
    if (priority == "MEDIUM") color = Colors.blue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(
        priority,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
