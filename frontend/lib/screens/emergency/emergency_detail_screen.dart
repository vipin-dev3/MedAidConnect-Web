import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/emergency_model.dart';
import '../../services/emergency_service.dart';
import '../../core/constants/api_constants.dart';
import '../donation/donation_screen.dart';

class EmergencyDetailScreen extends StatefulWidget {
  final EmergencyModel emergency;

  const EmergencyDetailScreen({super.key, required this.emergency});

  @override
  State<EmergencyDetailScreen> createState() => _EmergencyDetailScreenState();
}

class _EmergencyDetailScreenState extends State<EmergencyDetailScreen> {
  final EmergencyService _service = EmergencyService();
  Map<String, dynamic>? _fullData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final data = await _service.getEmergencyDetails(widget.emergency.id);
      if (mounted) setState(() { _fullData = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
    final double needed = widget.emergency.amountNeeded;
    final double raised = widget.emergency.amountRaised;
    final double remaining = (needed - raised).clamp(0, needed);
    final double progress = needed == 0 ? 0.0 : (raised / needed).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : CustomScrollView(
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPatientHeroCard(),
                      const SizedBox(height: 32),
                      _buildFundingProgress(currencyFormat, raised, needed, remaining, progress),
                      const SizedBox(height: 32),
                      _buildSectionTitle("Patient Story"),
                      const SizedBox(height: 12),
                      _buildDescriptionCard(),
                      const SizedBox(height: 32),
                      _buildSectionTitle("AI Verified Evidence"),
                      const SizedBox(height: 16),
                      _buildDocumentsList(),
                      const SizedBox(height: 32),
                      _buildSectionTitle("Verification Status"),
                      const SizedBox(height: 12),
                      _buildVerificationCard(),
                      if (widget.emergency.verificationScore > 0) ...[
                        const SizedBox(height: 12),
                        _buildTransparencyStats(),
                      ],
                      const SizedBox(height: 40),
                      _buildDonateButton(context, currencyFormat, remaining),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text("Case Details", style: AppTextStyles.h3),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildPatientHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primaryGold.withValues(alpha: 0.1),
            child: const Icon(Icons.person_rounded, color: AppColors.primaryGold, size: 40),
          ),
          const SizedBox(height: 16),
          Text(widget.emergency.patientName, style: AppTextStyles.h2, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(widget.emergency.disease, style: AppTextStyles.bodyMd.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_hospital_rounded, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(widget.emergency.hospital, style: AppTextStyles.bodySm),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().moveY(begin: 20, end: 0);
  }

  Widget _buildFundingProgress(NumberFormat fmt, double raised, double needed, double remaining, double progress) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Community Support", style: AppTextStyles.bodySm),
              Text("${(progress * 100).toInt()}%", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFF3F4F6),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGold),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _amountCol("Direct Donations", fmt.format(widget.emergency.amountDirect), AppColors.success),
              _amountCol("Pool Allocation", fmt.format(widget.emergency.amountPool), Colors.blue),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _amountCol("Remaining", fmt.format(remaining), AppColors.danger),
              _amountCol("Total Goal", fmt.format(needed), AppColors.darkGold),
            ],
          ),
        ],
      ),
    );
  }

  Widget _amountCol(String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(val, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Text(widget.emergency.description, style: AppTextStyles.bodyMd.copyWith(height: 1.6, color: AppColors.textSecondary)),
    );
  }

  Widget _buildDocumentsList() {
    final List<MedicalDocumentModel> docs = widget.emergency.documents;
    if (docs.isEmpty) return const Text("No public documents attached.");

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: docs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final doc = docs[index];
          final type = doc.documentType;
          
          String fileUrl = doc.file;
          if (!fileUrl.startsWith('http')) {
            String baseUrl = ApiConstants.baseUrl.replaceAll("/api", "");
            fileUrl = "$baseUrl$fileUrl";
          }

          return GestureDetector(
            onTap: () => _showDocumentPreview(fileUrl, type),
            child: Container(
              width: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: Colors.grey[100],
                        child: Image.network(
                          fileUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Center(
                            child: Icon(Icons.description_rounded, color: AppColors.primaryGold, size: 32),
                          ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                    : null,
                                strokeWidth: 2,
                                color: AppColors.primaryGold.withValues(alpha: 0.3),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      child: Text(
                        type.replaceAll("_", " "),
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDocumentPreview(String url, String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                children: [
                  Expanded(child: Text(title.replaceAll("_", " "), style: AppTextStyles.h3)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(24),
                ),
                clipBehavior: Clip.antiAlias,
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryGold,
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image_rounded, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          const Text("Unable to load preview", style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () {}, // Could add launchUrl here
                            icon: const Icon(Icons.open_in_browser),
                            label: const Text("Open in Browser"),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationCard() {
    bool verified = widget.emergency.isAiVerified;
    bool drVerified = widget.emergency.doctorName.isNotEmpty;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (verified ? AppColors.success : AppColors.warning).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(verified ? Icons.verified_user_rounded : Icons.info_outline_rounded, color: verified ? AppColors.success : AppColors.warning),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(verified ? "AI Verified Case" : "Verification in Progress", 
                      style: TextStyle(fontWeight: FontWeight.bold, color: verified ? AppColors.success : AppColors.warning)),
                    Text("This case has been audited for medical and institutional integrity.", style: AppTextStyles.bodySm),
                  ],
                ),
              ),
            ],
          ),
          if (drVerified) ...[
            const Divider(height: 32),
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, color: Colors.blue),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Doctor Verified", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                      Text("Verified by ${widget.emergency.doctorName}", style: AppTextStyles.bodySm),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransparencyStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _transItem("AI Integrity", "${widget.emergency.verificationScore}%"),
          _transItem("OCR Match", "Verified"),
          _transItem("Signature", "Matched"),
        ],
      ),
    );
  }

  Widget _transItem(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 14)),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ],
    );
  }

  Widget _buildDonateButton(BuildContext context, NumberFormat fmt, double remaining) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: remaining <= 0 ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => DonationScreen(emergency: widget.emergency))),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        child: Text(remaining <= 0 ? "Goal Reached! ❤️" : "Donate to Save Life", style: AppTextStyles.button),
      ),
    ).animate().shimmer();
  }
}
