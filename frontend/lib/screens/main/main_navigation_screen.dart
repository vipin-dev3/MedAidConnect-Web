import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../home/donor_dashboard_screen.dart';
import '../emergency/emergency_list_screen.dart';
import '../profile/profile_screen.dart';
import '../welcome/pooled_fund_screen.dart';
import '../../services/websocket_service.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int currentIndex = 0;
  DateTime? lastPressed;

  final List<Widget> pages = [
    const DonorDashboardScreen(),
    const EmergencyListScreen(),
    const PooledFundScreen(showContinueButton: false),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WebSocketService().connect();
    WebSocketService().messages.listen(_handleRealTimeMessage);
  }

  void _handleRealTimeMessage(Map<String, dynamic> data) {
    if (!mounted) return;
    
    // Check if this is a Recovery Story event
    if (data['event_type'] == "RECOVERY_STORY") {
      _showRecoveryCelebration(data);
      return;
    }

    // Default: Show a global snackbar for any incoming notification
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(data['message'], style: const TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: AppColors.primaryGold,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showRecoveryCelebration(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (data['recovery_image_url'] != null)
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    child: Image.network(
                      data['recovery_image_url'],
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 80),
                  ),
                Positioned(
                  top: 20,
                  right: 20,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Text("Impact Achieved! ❤️", style: AppTextStyles.h2.copyWith(color: AppColors.primaryGold)),
                  const SizedBox(height: 16),
                  Text(
                    "Recovery for ${data['patient_name']}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    data['thank_you_note'] ?? "Your contribution helped save a life. Thank you for your kindness.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text("Share this News"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = !Responsive.isMobile(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (currentIndex != 0) {
          setState(() => currentIndex = 0);
          return;
        }

        final now = DateTime.now();
        if (lastPressed == null || now.difference(lastPressed!) > const Duration(seconds: 2)) {
          lastPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Press back again to exit"),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        
        // If within 2 seconds, we allow popping which exits the app
        Navigator.of(context).pop();
      },
      child: Scaffold(
        body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) => setState(() => currentIndex = index),
              backgroundColor: Colors.white,
              selectedIconTheme: const IconThemeData(color: AppColors.primaryGold),
              unselectedIconTheme: const IconThemeData(color: AppColors.textMuted),
              selectedLabelTextStyle: GoogleFonts.poppins(color: AppColors.primaryGold, fontSize: 12, fontWeight: FontWeight.bold),
              unselectedLabelTextStyle: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 12),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.home_rounded), label: Text("Home")),
                NavigationRailDestination(icon: Icon(Icons.add_box_rounded), label: Text("Emergencies")),
                NavigationRailDestination(icon: Icon(Icons.shield_rounded), label: Text("Transparency")),
                NavigationRailDestination(icon: Icon(Icons.history_rounded), label: Text("Profile")),
              ],
            ),
          Expanded(child: pages[currentIndex]),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : Container(
              decoration: BoxDecoration(
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
              ),
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: (index) => setState(() => currentIndex = index),
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                selectedItemColor: AppColors.primaryGold,
                unselectedItemColor: AppColors.textMuted,
                selectedLabelStyle: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold),
                unselectedLabelStyle: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500),
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
                  BottomNavigationBarItem(icon: Icon(Icons.add_box_rounded), label: "Emergencies"),
                  BottomNavigationBarItem(icon: Icon(Icons.shield_rounded), label: "Transparency"),
                  BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: "Profile"),
                ],
              ),
            ),
      ),
    );
  }
}
