import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/donor_dashboard_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final DonorDashboardService _service = DonorDashboardService();
  final NumberFormat _fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0, locale: 'en_IN');
  
  bool _loading = true;
  List<dynamic> _leaderboard = [];

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }

  Future<void> _fetchLeaderboard() async {
    final data = await _service.getLeaderboard();
    if (mounted) {
      setState(() {
        _leaderboard = data;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Impact Leaderboard"),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: _loading 
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : RefreshIndicator(
              onRefresh: _fetchLeaderboard,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopThree()),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (_leaderboard.length <= 3) return null;
                          final item = _leaderboard[index + 3];
                          return _buildLeaderboardTile(item, index + 4);
                        },
                        childCount: (_leaderboard.length - 3).clamp(0, 7),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTopThree() {
    if (_leaderboard.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_leaderboard.length > 1) _topDonorCard(_leaderboard[1], 2, 110),
          _topDonorCard(_leaderboard[0], 1, 140),
          if (_leaderboard.length > 2) _topDonorCard(_leaderboard[2], 3, 100),
        ],
      ),
    );
  }

  Widget _topDonorCard(dynamic donor, int rank, double height) {
    Color medalColor = rank == 1 ? const Color(0xFFFFD700) : (rank == 2 ? const Color(0xFFC0C0C0) : const Color(0xFFCD7F32));
    
    return Column(
      children: [
        Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 15),
              height: height,
              width: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [medalColor.withOpacity(0.8), medalColor.withOpacity(0.4)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(donor['username'], 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(_fmt.format(donor['total_impact']), 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.background,
                child: Text(donor['username'][0].toUpperCase(), style: TextStyle(color: medalColor, fontWeight: FontWeight.bold)),
              ),
            ),
            Positioned(
              top: 40,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: medalColor, shape: BoxShape.circle),
                child: Text("$rank", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: (rank * 100).ms).scale(curve: Curves.easeOutBack);
  }

  Widget _buildLeaderboardTile(dynamic item, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: item['is_me'] ? AppColors.primaryGold.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: item['is_me'] ? AppColors.primaryGold.withOpacity(0.2) : Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text("$rank", style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.background,
            child: Text(item['username'][0].toUpperCase()),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['username'], style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                Text(item['rank'], style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Text(_fmt.format(item['total_impact']), 
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    ).animate().fadeIn(delay: (rank * 50).ms).moveX(begin: 20, end: 0);
  }
}
