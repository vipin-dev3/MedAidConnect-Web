import 'package:flutter/material.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/utils/lifecycle_manager.dart';
import 'package:frontend/screens/welcome/welcome_screen.dart';
import 'package:frontend/screens/auth/login_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(
    const MedAidConnect(),
  );
}

class MedAidConnect extends StatelessWidget {
  const MedAidConnect({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LifecycleManager(
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'MedAidConnect',
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const WelcomeScreen(),
          '/login': (context) => const LoginScreen(),
        },
      ),
    );
  }
}
