import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/emergency_service.dart';
import 'emergency_detail_screen.dart';

class EmergencyListScreen extends StatefulWidget {
  const EmergencyListScreen({super.key});

  @override
  State<EmergencyListScreen> createState() => _EmergencyListScreenState();
}

class _EmergencyListScreenState extends State<EmergencyListScreen> {
  late Future<List<EmergencyModel>> emergenciesFuture;
  List<EmergencyModel> allEmergencies = [];
  List<EmergencyModel> filteredEmergencies = [];
  String selectedFilter = "All";
  final List<String> filters = ["All", "Critical", "Verified", "Funded"];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadEmergencies();
  }

  void loadEmergencies() {
    emergenciesFuture = EmergencyService().getEmergencies();
    emergenciesFuture.then((data) {
      setState(() {
        allEmergencies = data;
        filteredEmergencies = data;
      });
    });
  }

  void _onSearch(String query) {
    setState(() {
      filteredEmergencies = allEmergencies.where((e) {
        final matchesName = e.patientName.toLowerCase().contains(query.toLowerCase());
        final matchesDisease = e.disease.toLowerCase().contains(query.toLowerCase());
        final matchesHospital = e.hospital.toLowerCase().contains(query.toLowerCase());
        return matchesName || matchesDisease || matchesHospital;
      }).toList();
      
      if (selectedFilter != "All") {
        _applyFilter(selectedFilter);
      }
    });
  }

  void _applyFilter(String filter) {
    setState(() {
      selectedFilter = filter;
      List<EmergencyModel> baseList = allEmergencies;
      
      // Re-apply search query if exists
      if (_searchController.text.isNotEmpty) {
        baseList = baseList.where((e) {
          final q = _searchController.text.toLowerCase();
          return e.patientName.toLowerCase().contains(q) || 
                 e.disease.toLowerCase().contains(q) || 
                 e.hospital.toLowerCase().contains(q);
        }).toList();
      }

      if (filter == "All") {
        filteredEmergencies = baseList;
      } else if (filter == "Verified") {
        filteredEmergencies = baseList.where((e) => e.status == "APPROVED" && e.isAiVerified).toList();
      } else if (filter == "Critical") {
        filteredEmergencies = baseList.where((e) => e.priority == "CRITICAL").toList();
      } else if (filter == "Funded") {
        filteredEmergencies = baseList.where((e) {
          final n = double.tryParse(e.amountNeeded) ?? 0;
          final r = double.tryParse(e.amountRaised) ?? 0;
          return e.status == "FUNDED" || (n > 0 && r >= n);
        }).toList();
      }
    });
  }

  Future<void> refreshData() async {
    loadEmergencies();
    await emergenciesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Emergencies", style: AppTextStyles.h2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              _buildSearchBox(),
              _buildFilterChips(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: refreshData,
                  color: AppColors.primaryGold,
                  child: filteredEmergencies.isEmpty && _searchController.text.isNotEmpty
                      ? _buildNoResults()
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: filteredEmergencies.length,
                          itemBuilder: (context, index) => _buildEmergencyCard(filteredEmergencies[index], index),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _onSearch,
          decoration: InputDecoration(
            hintText: "Search patient, disease or hospital...",
            hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryGold, size: 22),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    ).animate().fadeIn().moveY(begin: -10, end: 0);
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text("No results found for \"${_searchController.text}\"", style: AppTextStyles.bodyMd),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isSelected = selectedFilter == filters[index];
          return FilterChip(
            label: Text(filters[index]),
            selected: isSelected,
            onSelected: (val) => _applyFilter(filters[index]),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          );
        },
      ),
    );
  }

  Widget _buildEmergencyCard(EmergencyModel emergency, int index) {
    final needed = double.tryParse(emergency.amountNeeded) ?? 0;
    final raised = double.tryParse(emergency.amountRaised) ?? 0;
    final progress = needed == 0 ? 0.0 : (raised / needed).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EmergencyDetailScreen(emergency: emergency)),
        ),
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.emergency_rounded, color: AppColors.primaryGold, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          emergency.disease,
                          style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          emergency.hospital,
                          style: AppTextStyles.bodySm,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _buildVerifiedBadge(emergency),
                ],
              ),
              const SizedBox(height: 20),
              Text("Funds Needed", style: AppTextStyles.label.copyWith(fontSize: 10)),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "₹ ${NumberFormat('#,##,###').format(needed)}",
                    style: AppTextStyles.h3.copyWith(color: AppColors.darkGold),
                  ),
                  Text("${(progress * 100).toInt()}%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFF3F4F6),
                  valueColor: const AlwaysStoppedAnimation(AppColors.primaryGold),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text("Posted 2h ago", style: AppTextStyles.bodySm), 
                  const Spacer(),
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text("Delhi", style: AppTextStyles.bodySm), 
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveY(begin: 10, end: 0);
  }

  Widget _buildVerifiedBadge(EmergencyModel caseModel) {
    if (!caseModel.isAiVerified) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 12),
            const SizedBox(width: 4),
            Text("Pending AI",
                style: AppTextStyles.bodySm.copyWith(color: AppColors.warning, fontWeight: FontWeight.bold, fontSize: 10)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 12),
          const SizedBox(width: 4),
          Text("AI Verified (${caseModel.verificationScore}%)",
              style: AppTextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 10)),
        ],
      ),
    );
  }
}
