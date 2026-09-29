import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'hospital_terms_screen.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/toast_utils.dart';
import '../../services/auth_service.dart';
import '../main/main_navigation_screen.dart';
import '../hospital/hospital_dashboard_screen.dart';
import '../review/review_dashboard_screen.dart';
import '../admin/super_admin_dashboard_screen.dart';
import '../../models/user_model.dart';
import '../welcome/role_selection_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? successMessage;
  const LoginScreen({super.key, this.successMessage});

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

      await _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;
      ToastUtils.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> loginWithGoogle() async {
    try {
      setState(() => loading = true);
      final bool success = await AuthService().loginWithGoogle();
      if (!success) return; // User closed or dismissed the Google popup
      await _navigateToDashboard();
    } catch (e) {
      if (!mounted) return;
      ToastUtils.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _navigateToDashboard() async {
    final UserModel user = await AuthService().getProfile();
    final String role = user.role.toUpperCase();
    debugPrint("SUCCESSFUL LOGIN. ROLE: $role");

    if (!mounted) return;

    Widget destination;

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

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destination),
      (route) => false,
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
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
                    AppColors.primaryGold.withOpacity(0.15),
                    AppColors.primaryGold.withOpacity(0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: const Duration(milliseconds: 1200)).scale(begin: const Offset(0.5, 0.5)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: isDesktop ? 40 : 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: isDesktop ? const EdgeInsets.all(40) : EdgeInsets.zero,
                    decoration: isDesktop
                        ? BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                            border: Border.all(color: Colors.black.withOpacity(0.04)),
                          )
                        : null,
                    child: Column(
                    children: [
                      if (widget.successMessage != null)
                        Container(
                          margin: const EdgeInsets.only(top: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.success.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: AppColors.success),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.successMessage!,
                                  style: AppTextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn().moveY(begin: -10, end: 0),

                      const SizedBox(height: 40),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGold.withOpacity(0.1),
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
                              "Login with your credentials",
                              style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: const Duration(milliseconds: 500)).moveX(begin: -20, end: 0),

                      const SizedBox(height: 32),

                      TextField(
                        controller: usernameController,
                        decoration: const InputDecoration(
                          labelText: "Username",
                          hintText: "Enter your username",
                          prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.primaryGold),
                        ),
                      ).animate().fadeIn(delay: const Duration(milliseconds: 600)),

                      const SizedBox(height: 16),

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
                      ).animate().fadeIn(delay: const Duration(milliseconds: 650)),

                      const SizedBox(height: 16),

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
                      ).animate().fadeIn(delay: const Duration(milliseconds: 700)),

                      const SizedBox(height: 32),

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
                              : Text("Login to Account", style: AppTextStyles.button),
                        ),
                      ).animate().fadeIn(delay: const Duration(milliseconds: 800)).scale(begin: const Offset(0.9, 0.9)),

                      const SizedBox(height: 32),

                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text("OR", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ).animate().fadeIn(delay: const Duration(milliseconds: 850)),

                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: loading ? null : loginWithGoogle,
                          icon: SvgPicture.asset(
                            'assets/icons/google_logo.svg',
                            height: 24,
                          ),
                          label: Text(
                            "Continue with Google",
                            style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            side: BorderSide(color: Colors.black.withOpacity(0.1)),
                          ),
                        ),
                      ).animate().fadeIn(delay: const Duration(milliseconds: 900)),

                      const SizedBox(height: 12),

                      Text(
                        "Note: Google Login is reserved for Donors",
                        style: AppTextStyles.label.copyWith(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                      ).animate().fadeIn(delay: const Duration(milliseconds: 950)),

                      const SizedBox(height: 48),

                      Text("New to MedAidConnect?", style: AppTextStyles.bodyMd),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _registerLink("Donor Sign Up", () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                            );
                          }),
                          const SizedBox(width: 24),
                          _registerLink("Hospital Registration", () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const HospitalTermsScreen()),
                            );
                          }),
                        ],
                      ).animate().fadeIn(delay: const Duration(milliseconds: 1000)),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _registerLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: AppTextStyles.bodyMd.copyWith(
          color: AppColors.primaryGold,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
