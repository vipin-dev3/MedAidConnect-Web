import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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

  @override
  void initState() {
    super.initState();
    _loadPoolData();
  }

  Future<void> _loadPoolData() async {
    try {
      final stats = await _service.getPoolStatus();
      if (mounted) {
        setState(() {
          _poolStats = stats;
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Hospital Transparency", style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTransparencyHeader(),
            const SizedBox(height: 32),
            _buildPooledMoneyOverview(),
            const SizedBox(height: 32),
            _buildPoolGrowthChart(),
            const SizedBox(height: 32),
            _buildStatsGrid(),
            const SizedBox(height: 40),
            _buildSectionTitle("Verified Hospitals"),
            const SizedBox(height: 16),
            _buildVerifiedHospitalsList(),
            const SizedBox(height: 32),
            _buildSectionTitle("Live Utilization Ledger"),
            const SizedBox(height: 16),
            _buildUtilizationLedger(),
            if (widget.showContinueButton) ...[
              const SizedBox(height: 40),
              _buildContinueButton(),
            ],
            const SizedBox(height: 50),
          ],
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
        Text("Hospital Transparency", style: AppTextStyles.h2),
        const SizedBox(height: 8),
        Text(
          "We believe in complete transparency. See how every rupee is used to save lives.",
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ).animate().fadeIn().moveY(begin: -20, end: 0);
  }

  Widget _buildPooledMoneyOverview() {
    final balance = double.tryParse(_poolStats?['current_balance']?.toString() ?? '0') ?? 0;
    final capacity = double.tryParse(_poolStats?['max_capacity']?.toString() ?? '2000000') ?? 2000000;
    final fillPercent = double.tryParse(_poolStats?['fill_percentage']?.toString() ?? '0') ?? 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20)],
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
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
                    {'title': 'Max Capacity', 'value': capacity - balance},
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
                      Text("Total Pooled Amount", style: AppTextStyles.bodySm),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildTrendIndicator("+$fillPercent% capacity reached"),
        ],
      ),
    ).animate().scale(delay: const Duration(milliseconds: 200), duration: const Duration(milliseconds: 400));
  }

  Widget _buildPoolGrowthChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Pool Growth", style: AppTextStyles.h3),
              _buildChartFilter(),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                isVisible: true,
                majorGridLines: const MajorGridLines(width: 0),
                labelStyle: AppTextStyles.bodySm.copyWith(fontSize: 10),
              ),
              primaryYAxis: NumericAxis(isVisible: false),
              plotAreaBorderWidth: 0,
              tooltipBehavior: TooltipBehavior(enable: true, header: '', canShowMarker: true),
              series: <CartesianSeries>[
                SplineAreaSeries<Map<String, dynamic>, String>(
                  dataSource: const [
                    {'day': '19 May', 'value': 50000},
                    {'day': '20 May', 'value': 85000},
                    {'day': '21 May', 'value': 120000},
                    {'day': '22 May', 'value': 110000},
                    {'day': '23 May', 'value': 155000},
                    {'day': '24 May', 'value': 195000},
                    {'day': '25 May', 'value': 245780},
                  ],
                  xValueMapper: (data, _) => data['day'],
                  yValueMapper: (data, _) => data['value'],
                  gradient: LinearGradient(
                    colors: [AppColors.primaryGold.withValues(alpha: 0.4), AppColors.primaryGold.withValues(alpha: 0.0)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderColor: AppColors.primaryGold,
                  borderWidth: 3,
                  markerSettings: const MarkerSettings(isVisible: true, color: Colors.white, borderColor: AppColors.primaryGold, borderWidth: 2),
                )
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 400));
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.35,
      children: [
        _buildMiniStatCard("Total Donations", 1248, "+18", Icons.favorite_rounded),
        _buildMiniStatCard("Total Disbursed", 185000, "+10", Icons.outbound_rounded, isCurrency: true),
        _buildMiniStatCard("Active Hospitals", 28, "+2", Icons.local_hospital_rounded),
        _buildMiniStatCard("Lives Impacted", 3452, "+245", Icons.people_rounded),
      ],
    ).animate().fadeIn(delay: const Duration(milliseconds: 600)).moveY(begin: 20, end: 0);
  }

  Widget _buildMiniStatCard(String title, num value, String trend, IconData icon, {bool isCurrency = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 16, color: AppColors.primaryGold.withValues(alpha: 0.6)),
              _buildTrendIndicator(trend, small: true, iconOnly: true),
            ],
          ),
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(seconds: 2),
            curve: Curves.easeOutQuart,
            builder: (context, val, child) {
              String formatted = isCurrency 
                  ? "₹ ${NumberFormat('#,##,###').format(val.toInt())}" 
                  : NumberFormat('#,###').format(val.toInt());
              if (isCurrency && val >= 100000) formatted = "₹ ${(val/100000).toStringAsFixed(2)}L";
              
              return Text(formatted, style: AppTextStyles.h3.copyWith(fontSize: 20));
            },
          ),
          const SizedBox(height: 2),
          Text(title, style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildVerifiedHospitalsList() {
    final hospitals = [
      {"name": "Apollo Hospital", "location": "New Delhi", "cases": "452"},
      {"name": "Manipal Hospital", "location": "Bangalore", "cases": "312"},
      {"name": "Fortis Healthcare", "location": "Mumbai", "cases": "289"},
    ];

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hospitals.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          return Container(
            width: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primaryGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.local_hospital_rounded, color: AppColors.primaryGold, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hospitals[index]["name"]!, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text("${hospitals[index]["cases"]} cases saved", style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: const Duration(milliseconds: 800));
  }

  Widget _buildUtilizationLedger() {
    final ledger = [
      {"patient": "Amit Kumar", "hospital": "Apollo Hospital", "amount": 125000, "date": "Just now"},
      {"patient": "Sita Sharma", "hospital": "Manipal Bangalore", "amount": 45000, "date": "2h ago"},
      {"patient": "Rahul Verma", "hospital": "Fortis Mumbai", "amount": 80000, "date": "5h ago"},
    ];

    return Column(
      children: ledger.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.background,
              child: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryGold, size: 18),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item["patient"] as String, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                  Text(item["hospital"] as String, style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.link_rounded, size: 12, color: AppColors.primaryGold),
                      const SizedBox(width: 4),
                      Text(
                        "Verified on Blockchain",
                        style: AppTextStyles.bodySm.copyWith(fontSize: 9, color: AppColors.primaryGold, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text("- ${currencyFormat.format(item["amount"])}", style: AppTextStyles.bodyMd.copyWith(color: AppColors.danger, fontWeight: FontWeight.bold)),
                Text(item["date"] as String, style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
              ],
            ),
          ],
        ),
      )).toList(),
    ).animate().fadeIn(delay: const Duration(milliseconds: 1000));
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildTrendIndicator(String text, {bool small = false, bool iconOnly = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.arrow_upward_rounded, color: AppColors.success, size: small ? 10 : 14),
        if (!iconOnly) const SizedBox(width: 4),
        if (!iconOnly)
          Text(
            text,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
              fontSize: small ? 10 : 12,
            ),
          ),
      ],
    );
  }

  Widget _buildChartFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text("This Week", style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
          );
        },
        child: const Text("Continue to App"),
      ),
    );
  }
}
