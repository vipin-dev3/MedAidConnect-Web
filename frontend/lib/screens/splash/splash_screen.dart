import 'dart:async';

import 'package:flutter/material.dart';

import '../welcome/pooled_fund_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
  });

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    Timer(
      const Duration(
        seconds: 3,
      ),
          () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
            const PooledFundScreen(),
          ),
        );
      },
    );
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(
      backgroundColor:
      Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: const [

            Icon(
              Icons.favorite,
              size: 90,
              color: Color(
                0xFFD4AF37,
              ),
            ),

            SizedBox(
              height: 20,
            ),

            Text(
              "MedAidConnect",
              style: TextStyle(
                fontSize: 32,
                fontWeight:
                FontWeight.bold,
                color: Color(
                  0xFFD4AF37,
                ),
              ),
            ),

            SizedBox(
              height: 10,
            ),

            Text(
              "Connecting Hearts, Saving Lives",
            ),
          ],
        ),
      ),
    );
  }
}
