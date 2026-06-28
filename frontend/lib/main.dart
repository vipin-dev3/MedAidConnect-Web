import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

import 'screens/landing/landing_screen.dart';

void main() {
  runApp(
    const MedAidConnect(),
  );
}

class MedAidConnect
    extends StatelessWidget {

  const MedAidConnect({
    super.key,
  });

  @override
  Widget build(
      BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner:
      false,

      title: 'MedAidConnect',

      theme:
      AppTheme.lightTheme,

      home:
      const LandingScreen(),
    );
  }
}