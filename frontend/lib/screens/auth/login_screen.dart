import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../main/main_navigation_screen.dart';
import '../hospital/hospital_dashboard_screen.dart';
import '../review/review_dashboard_screen.dart';
import '../admin/super_admin_dashboard_screen.dart';
import '../../models/user_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  bool rememberMe = true;
  bool obscurePassword = true;

  Future<void> login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) return;

    try {
      setState(() => loading = true);

      await AuthService().login(
        usernameController.text.trim(),
        passwordController.text.trim(),
      );

      final UserModel user = await AuthService().getProfile();
      final String role = user.role.toUpperCase();
      debugPrint("SUCCESSFUL LOGIN. ROLE: $role");

      if (!mounted) return;

      Widget destination;
      
      // Robust role-based routing
      if (role.contains("HOSPITAL")) {
        destination = const HospitalDashboardScreen();
      } else if (role.contains("REVIEW")) {
        destination = const ReviewDashboardScreen();
      } else if (role.contains("ADMIN")) {
        destination = const SuperAdminDashboardScreen();
      } else if (role.contains("DONOR")) {
        destination = const MainNavigationScreen();
      } else {
        destination = const MainNavigationScreen();
      }

      debugPrint("NAVIGATING TO => ${destination.runtimeType}");

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Golden Wave Background
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryGold.withValues(alpha: 0.15),
                    AppColors.primaryGold.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: const Duration(milliseconds: 1200)).scale(begin: const Offset(0.5, 0.5)),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 60),

                  // Logo & Motto
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGold.withValues(alpha: 0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      size: 64,
                      color: AppColors.primaryGold,
                    ),
                  ).animate().scale(delay: const Duration(milliseconds: 200)).fadeIn(),

                  const SizedBox(height: 24),

                  Text(
                    "MedAidConnect",
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGold,
                      letterSpacing: -0.5,
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 300)).moveY(begin: 10, end: 0),

                  Text(
                    "Together We Save Lives",
                    style: AppTextStyles.subtitle.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 1.1,
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 400)),

                  const SizedBox(height: 48),

                  // Welcome Section
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome Back",
                          style: AppTextStyles.h1,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Login to continue your journey",
                          style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 500)).moveX(begin: -20, end: 0),

                  const SizedBox(height: 32),

                  // Text Fields
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: "Username",
                      hintText: "Enter your username",
                      prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.primaryGold),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 600)),

                  const SizedBox(height: 20),

                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: "Password",
                      hintText: "Enter your password",
                      prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryGold),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                      ),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 700)),

                  const SizedBox(height: 16),

                  // Remember Me & Forgot Password
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: rememberMe,
                              onChanged: (val) => setState(() => rememberMe = val!),
                              activeColor: AppColors.primaryGold,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text("Remember Me", style: AppTextStyles.bodySm),
                        ],
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          "Forgot Password?",
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.primaryGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: const Duration(milliseconds: 800)),

                  const SizedBox(height: 32),

                  // Login Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                            )
                          : Text("Login", style: AppTextStyles.button),
                    ),
                  ).animate().fadeIn(delay: const Duration(milliseconds: 900)).scale(begin: const Offset(0.9, 0.9)),

                  const SizedBox(height: 24),

                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ", style: AppTextStyles.bodyMd),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          "Sign Up",
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.primaryGold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: const Duration(milliseconds: 1000)),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
