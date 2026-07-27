import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/donor_dashboard_service.dart';
import '../../services/dashboard_refresh_service.dart';
import '../../services/websocket_service.dart';
import 'role_selection_screen.dart';

class PooledFundScreen extends StatefulWidget {
  final bool showContinueButton;
  const PooledFundScreen({super.key, this.showContinueButton = true});

  @override
  State<PooledFundScreen> createState() => _PooledFundScreenState();
}

class _PooledFundScreenState extends State<PooledFundScreen> with SingleTickerProviderStateMixin {
  final NumberFormat currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
  final DonorDashboardService _service = DonorDashboardService();
  
  late AnimationController _pulseController;
  Map<String, dynamic>? _poolStats;
  Map<String, dynamic>? _transparencyData;
  List<dynamic> _blockchainLogs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _loadAllTransparencyData();
    DashboardRefreshService.refreshNotifier.addListener(_onRefresh);
    WebSocketService().messages.listen((_) => _onRefresh());
  }

  @override
  void dispose() {
    DashboardRefreshService.refreshNotifier.removeListener(_onRefresh);
    _pulseController.dispose();
    super.dispose();
  }

  void _onRefresh() {
    if (mounted) _loadAllTransparencyData();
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
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Impact Transparency", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Premium Background Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryGold.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          _loading 
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
            : RefreshIndicator(
                onRefresh: _loadAllTransparencyData,
                color: AppColors.primaryGold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTransparencyHeader(),
                      const SizedBox(height: 32),
                      _buildPooledMoneyOverview(),
                      const SizedBox(height: 32),
                      _buildStatsGrid(),
                      const SizedBox(height: 40),
                      _buildSectionTitle("Live Utilization Ledger", Icons.receipt_long_rounded),
                      const SizedBox(height: 8),
                      Text("Track how funds are being disbursed to hospitals", style: AppTextStyles.bodySm),
                      const SizedBox(height: 16),
                      _buildUtilizationLedger(),
                      const SizedBox(height: 32),
                      _buildSectionTitle("Immutable Blockchain Logs", Icons.security_rounded),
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
        ],
      ),
    );
  }

  Widget _buildTransparencyHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGold.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              )
            ],
          ),
          child: const Icon(Icons.shield_rounded, color: AppColors.primaryGold, size: 48),
        ),
        const SizedBox(height: 24),
        Text("Total Accountability", style: AppTextStyles.h2.copyWith(fontSize: 28)),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "MedAidConnect provides an unfiltered view of all platform funds and blockchain-verified disbursements.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
        ),
      ],
    ).animate().fadeIn().moveY(begin: -20, end: 0);
  }

  Widget _buildPooledMoneyOverview() {
    final balance = double.tryParse(_poolStats?['current_balance']?.toString() ?? '0') ?? 0;
    final capacity = double.tryParse(_poolStats?['max_capacity']?.toString() ?? '2000000') ?? 2000000;
    final fillPercent = _poolStats?['fill_percentage'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 12),
          )
        ],
        border: Border.all(color: Colors.black.withOpacity(0.02)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Expanded(
                child: Text(
                  "Blockchain Verified Pool", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _buildLiveIndicator(),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 220,
            child: SfCircularChart(
              series: <CircularSeries>[
                DoughnutSeries<Map<String, dynamic>, String>(
                  dataSource: [
                    {'title': 'Current Balance', 'value': balance},
                    {'title': 'Max Capacity', 'value': (capacity - balance).clamp(0, capacity)},
                  ],
                  xValueMapper: (data, _) => data['title'],
                  yValueMapper: (data, _) => data['value'],
                  pointColorMapper: (data, _) => data['title'] == 'Current Balance' 
                    ? AppColors.primaryGold 
                    : const Color(0xFFF3F4F6),
                  innerRadius: '82%',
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
                      Text(currencyFormat.format(balance), 
                        style: GoogleFonts.poppins(
                          fontSize: 26, 
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text("Active Pool", style: AppTextStyles.bodySm.copyWith(letterSpacing: 1.2)),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up_rounded, color: AppColors.success, size: 18),
                const SizedBox(width: 8),
                Text("$fillPercent% of target reached", 
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.success, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack);
  }

  Widget _buildLiveIndicator() {
    return FadeTransition(
      opacity: _pulseController,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.danger.withOpacity(0.5), width: 0.5),
        ),
        child: const Text(
          "LIVE",
          style: TextStyle(
            color: AppColors.danger,
            fontSize: 8,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    final disbursed = _transparencyData?['total_disbursed'] ?? 0.0;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isSmall = constraints.maxWidth < 600;
        
        return Row(
          children: [
            Expanded(
              child: _buildGradientStatCard(
                "Total Disbursed", 
                currencyFormat.format(disbursed), 
                Icons.outbound_rounded,
                AppColors.goldGradient,
                isSmall,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildGradientStatCard(
                "Direct Impact", 
                "${_blockchainLogs.length} Verified", 
                Icons.verified_rounded,
                const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                isSmall,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGradientStatCard(String title, String value, IconData icon, Gradient gradient, bool isSmall) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 16 : 24),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: isSmall ? 20 : 28, color: Colors.white.withOpacity(0.8)),
          SizedBox(height: isSmall ? 16 : 24),
          Text(value, 
            style: GoogleFonts.poppins(
              color: Colors.white, 
              fontSize: isSmall ? 16 : 22, 
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(title, 
            style: TextStyle(
              color: Colors.white70, 
              fontSize: isSmall ? 9 : 12,
              fontWeight: FontWeight.w500,
            ),
          ),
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black.withOpacity(0.03)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.local_hospital_rounded, color: AppColors.primaryGold, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item["patient"], style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                  Text(item["hospital"], style: AppTextStyles.bodySm.copyWith(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text("- ${currencyFormat.format(item["amount"])}", 
                  style: GoogleFonts.poppins(
                    color: AppColors.danger, 
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Text("DISBURSED", style: TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      )).toList(),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildBlockchainLogs() {
    if (_blockchainLogs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Verifying Ethereum nodes...")));

    return Column(
      children: _blockchainLogs.map((log) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.link_rounded, size: 12, color: AppColors.primaryGold),
                      const SizedBox(width: 4),
                      Text("TX: ${log['tx_hash'].toString().substring(0, 8)}...", 
                        style: GoogleFonts.sourceCodePro(fontSize: 10, color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const Spacer(),
                Text(log['status'] ?? "IMMUTABLE", 
                  style: TextStyle(
                    fontSize: 8, 
                    fontWeight: FontWeight.bold, 
                    color: (log['status'] == "OFFLINE_VERIFIED") ? AppColors.warning : AppColors.success,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(_getLogText(log), 
                    style: AppTextStyles.bodySm.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 16),
              ],
            ),
          ],
        ),
      )).toList(),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0);
  }

  String _getLogText(dynamic log) {
    final String type = log['type'] ?? "";
    final String donor = log['donor'] ?? "Unknown";
    final String amount = currencyFormat.format(log['amount'] ?? 0);
    final String patient = log['emergency'] ?? "Patient";

    if (type == "POOL_ALLOCATION") {
      return "Emergency Pool allocated $amount to $patient";
    } else if (type == "POOL_DEPOSIT") {
      return "$donor contributed $amount to Pool";
    } else if (type == "EMERGENCY_DONATION") {
      return "$donor contributed $amount to $patient";
    }
    
    return "$donor contributed $amount";
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGold),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyles.h3),
      ],
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RoleSelectionScreen())),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold, 
          elevation: 8,
          shadowColor: AppColors.primaryGold.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        child: Text("Continue to App", style: AppTextStyles.button.copyWith(fontSize: 18)),
      ),
    );
  }
}
