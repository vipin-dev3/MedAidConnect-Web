import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/welcome/welcome_screen.dart';
import 'screens/auth/login_screen.dart';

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MedAidConnect',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}
