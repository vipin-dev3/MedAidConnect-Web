import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../home/donor_dashboard_screen.dart';
import '../emergency/emergency_list_screen.dart';
import '../profile/profile_screen.dart';
import '../welcome/pooled_fund_screen.dart';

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
