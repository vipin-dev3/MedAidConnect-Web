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
                        childCount: (_leaderboard.length - 3).clamp(0, 100),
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
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            "Top Contributors",
            style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, letterSpacing: 1.2),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (_leaderboard.length > 1) _topDonorCard(_leaderboard[1], 2, 140),
              _topDonorCard(_leaderboard[0], 1, 180),
              if (_leaderboard.length > 2) _topDonorCard(_leaderboard[2], 3, 130),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topDonorCard(dynamic donor, int rank, double height) {
    Color medalColor;
    
    switch(rank) {
      case 1: 
        medalColor = const Color(0xFFFFD700);
        break;
      case 2: 
        medalColor = const Color(0xFFC0C0C0);
        break;
      default: 
        medalColor = const Color(0xFFCD7F32);
        break;
    }
    
    return Column(
      children: [
        Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              height: height,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: medalColor.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: medalColor.withOpacity(0.3), width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      donor['username'], 
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.textPrimary),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _fmt.format(donor['total_impact']), 
                    style: GoogleFonts.poppins(color: AppColors.primaryGold, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            Positioned(
              top: -30,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: medalColor, width: 3),
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Text(
                        donor['username'][0].toUpperCase(),
                        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: medalColor),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -5,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: medalColor, shape: BoxShape.circle),
                      child: Icon(Icons.emoji_events_rounded, color: Colors.white, size: rank == 1 ? 16 : 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: (rank * 100).ms).moveY(begin: 30, end: 0, curve: Curves.easeOutBack);
  }

  Widget _buildLeaderboardTile(dynamic item, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: item['is_me'] ? AppColors.primaryGold.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: item['is_me'] ? AppColors.primaryGold.withOpacity(0.3) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              "$rank", 
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, 
                color: rank <= 5 ? AppColors.textPrimary : Colors.grey[400],
                fontSize: 16,
              ),
            ),
          ),
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black.withOpacity(0.05)),
            ),
            child: Center(
              child: Text(
                item['username'][0].toUpperCase(),
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.primaryGold),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['username'], 
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  item['rank'] ?? "Active Donor", 
                  style: GoogleFonts.poppins(color: AppColors.primaryGold, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmt.format(item['total_impact']), 
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 15),
              ),
              Text(
                "Impact", 
                style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (rank * 30).ms).moveX(begin: 10, end: 0);
  }
}
