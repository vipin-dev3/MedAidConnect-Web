import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';

class LandingScreen extends StatefulWidget {

  const LandingScreen({
    super.key,
  });

  @override
  State<LandingScreen> createState() =>
      _LandingScreenState();
}

class _LandingScreenState
    extends State<LandingScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  double pooledMoney = 0;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(
        seconds: 4,
      ),
    );

    controller.repeat(reverse: true);

    startMoneyAnimation();
  }

  void startMoneyAnimation() {

    Timer.periodic(
      const Duration(
        milliseconds: 40,
      ),
          (timer) {

        if (pooledMoney >= 2500000) {

          timer.cancel();

        } else {

          setState(() {

            pooledMoney += 25000;

          });

        }
      },
    );
  }

  @override
  void dispose() {

    controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      AppColors.background,

      body: SafeArea(

        child: Padding(

          padding:
          const EdgeInsets.all(24),

          child: Column(

            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              const Text(

                "MedAidConnect",

                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              const Text(

                "Pooling Humanity For Emergency Healthcare",

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 16,
                ),
              ),

              const SizedBox(
                height: 40,
              ),

              AnimatedBuilder(

                animation: controller,

                builder: (context, child) {

                  return Transform.scale(

                    scale:
                    1 +
                        (controller.value * 0.05),

                    child: Container(

                      height: 250,

                      width: 220,

                      decoration: BoxDecoration(

                        color: Colors.white.withValues(
                          alpha: 0.9,
                        ),

                        borderRadius:
                        BorderRadius.circular(
                          20,
                        ),

                        border: Border.all(
                          color:
                          AppColors.primaryGold,
                          width: 3,
                        ),

                        boxShadow: [

                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                          )
                        ],
                      ),

                      child: Column(

                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [

                          const Icon(
                            Icons.local_hospital,
                            size: 80,
                            color:
                            AppColors.primaryGold,
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          const Text(

                            "Pooled Fund",

                            style: TextStyle(
                              fontSize: 18,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Text(

                            "₹${pooledMoney.toInt()}",

                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight:
                              FontWeight.bold,
                              color:
                              AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(
                height: 50,
              ),

              SizedBox(

                width: double.infinity,

                height: 55,

                child: ElevatedButton(

                  style: ElevatedButton.styleFrom(

                    backgroundColor:
                    AppColors.primaryGold,
                  ),

                  onPressed: () {

                    Navigator.pushReplacement(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                        const LoginScreen(),
                      ),
                    );
                  },

                  child: const Text(

                    "Get Started",

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
