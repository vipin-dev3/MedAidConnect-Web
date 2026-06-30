import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/donor_dashboard_service.dart';
import 'role_selection_screen.dart';

class PooledFundScreen extends StatefulWidget {
  final bool showContinueButton;
  const PooledFundScreen({super.key, this.showContinueButton = true});

  @override
  State<PooledFundScreen> createState() => _PooledFundScreenState();
}

class _PooledFundScreenState extends State<PooledFundScreen> {
  final NumberFormat currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
  final DonorDashboardService _service = DonorDashboardService();
  
  Map<String, dynamic>? _poolStats;
  Map<String, dynamic>? _transparencyData;
  List<dynamic> _blockchainLogs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAllTransparencyData();
  }

  Future<void> _loadAllTransparencyData() async {
    try {
      final results = await Future.wait([
        _service.getPoolStatus(),
        _service.getTransparencyStats(),
        _service.getBlockchainLogs(),
      ]);
      
      if (mounted) {
        setState(() {
          _poolStats = results[0] as Map<String, dynamic>;
          _transparencyData = results[1] as Map<String, dynamic>;
          _blockchainLogs = results[2] as List<dynamic>;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Impact Transparency", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : RefreshIndicator(
            onRefresh: _loadAllTransparencyData,
            color: AppColors.primaryGold,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTransparencyHeader(),
                  const SizedBox(height: 32),
                  _buildPooledMoneyOverview(),
                  const SizedBox(height: 32),
                  _buildStatsGrid(),
                  const SizedBox(height: 40),
                  _buildSectionTitle("Live Utilization Ledger"),
                  const SizedBox(height: 8),
                  Text("Track how funds are being disbursed to hospitals", style: AppTextStyles.bodySm),
                  const SizedBox(height: 16),
                  _buildUtilizationLedger(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("Immutable Blockchain Logs"),
                  const SizedBox(height: 8),
                  Text("Verifiable transactions from the Ethereum ledger", style: AppTextStyles.bodySm),
                  const SizedBox(height: 16),
                  _buildBlockchainLogs(),
                  if (widget.showContinueButton) ...[
                    const SizedBox(height: 40),
                    _buildContinueButton(),
                  ],
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildTransparencyHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryGold.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.shield_rounded, color: AppColors.primaryGold, size: 48),
        ),
        const SizedBox(height: 16),
        Text("Total Accountability", style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text(
          "MedAidConnect provides an unfiltered view of all platform funds and blockchain-verified disbursements.",
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ).animate().fadeIn().moveY(begin: -20, end: 0);
  }

  Widget _buildPooledMoneyOverview() {
    final balance = double.tryParse(_poolStats?['current_balance']?.toString() ?? '0') ?? 0;
    final capacity = double.tryParse(_poolStats?['max_capacity']?.toString() ?? '2000000') ?? 2000000;
    final fillPercent = _poolStats?['fill_percentage'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20)],
      ),
      child: Column(
        children: [
          Text("Pooled Money Overview", style: AppTextStyles.h3),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: SfCircularChart(
              series: <CircularSeries>[
                DoughnutSeries<Map<String, dynamic>, String>(
                  dataSource: [
                    {'title': 'Current Balance', 'value': balance},
                    {'title': 'Max Capacity', 'value': (capacity - balance).clamp(0, capacity)},
                  ],
                  xValueMapper: (data, _) => data['title'],
                  yValueMapper: (data, _) => data['value'],
                  pointColorMapper: (data, _) => data['title'] == 'Current Balance' ? AppColors.primaryGold : const Color(0xFFF3F4F6),
                  innerRadius: '80%',
                  radius: '100%',
                  cornerStyle: CornerStyle.bothCurve,
                  animationDuration: 1500,
                )
              ],
              annotations: <CircularChartAnnotation>[
                CircularChartAnnotation(
                  widget: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currencyFormat.format(balance), style: AppTextStyles.h2),
                      Text("Active Pool", style: AppTextStyles.bodySm),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.trending_up, color: AppColors.success, size: 16),
              const SizedBox(width: 4),
              Text("$fillPercent% of daily goal reached", style: AppTextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    ).animate().scale(delay: const Duration(milliseconds: 200), duration: const Duration(milliseconds: 400));
  }

  Widget _buildStatsGrid() {
    final disbursed = _transparencyData?['total_disbursed'] ?? 0.0;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildMiniStatCard("Total Disbursed", disbursed, Icons.outbound_rounded, isCurrency: true),
        _buildMiniStatCard("Direct Impact", _blockchainLogs.length, Icons.verified_rounded, isCurrency: false),
      ],
    );
  }

  Widget _buildMiniStatCard(String title, num value, IconData icon, {required bool isCurrency}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primaryGold.withValues(alpha: 0.6)),
          const Spacer(),
          Text(isCurrency ? currencyFormat.format(value) : value.toString(), 
            style: AppTextStyles.h3.copyWith(fontSize: 18)),
          Text(title, style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildUtilizationLedger() {
    final List ledger = _transparencyData?['utilization_ledger'] ?? [];
    if (ledger.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No fund releases yet.")));

    return Column(
      children: ledger.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            const CircleAvatar(backgroundColor: AppColors.background, child: Icon(Icons.local_hospital_rounded, color: AppColors.primaryGold, size: 18)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item["patient"], style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                  Text(item["hospital"], style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
                ],
              ),
            ),
            Text("- ${currencyFormat.format(item["amount"])}", style: AppTextStyles.bodyMd.copyWith(color: AppColors.danger, fontWeight: FontWeight.bold)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildBlockchainLogs() {
    if (_blockchainLogs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Verifying Ethereum nodes...")));

    return Column(
      children: _blockchainLogs.map((log) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.link_rounded, size: 14, color: AppColors.primaryGold),
                const SizedBox(width: 8),
                Text("Hash: ${log['tx_hash'].toString().substring(0, 10)}...", style: GoogleFonts.sourceCodePro(fontSize: 10, color: Colors.grey)),
                const Spacer(),
                const Text("IMMUATBLE", style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.success)),
              ],
            ),
            const SizedBox(height: 8),
            Text("${log['donor']} contributed ${currencyFormat.format(log['amount'])}", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RoleSelectionScreen())),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        child: Text("Continue to App", style: AppTextStyles.button),
      ),
    );
  }
}
