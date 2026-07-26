import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'register_hospital_screen.dart';

class HospitalTermsScreen extends StatefulWidget {
  const HospitalTermsScreen({super.key});

  @override
  State<HospitalTermsScreen> createState() => _HospitalTermsScreenState();
}

class _HospitalTermsScreenState extends State<HospitalTermsScreen> {
  bool _isAccepted = false;

  final List<Map<String, String>> _terms = [
    {
      "title": "1. Authenticity of Information",
      "content": "The hospital agrees to provide accurate, complete, and up-to-date institutional information during registration. Any false or misleading information may result in rejection or suspension of the hospital account."
    },
    {
      "title": "2. Responsibility for Medical Documents",
      "content": "The hospital is solely responsible for the authenticity of all medical reports, prescriptions, laboratory results, discharge summaries, and supporting documents uploaded to the platform."
    },
    {
      "title": "3. Authorized Personnel",
      "content": "The hospital confirms that only authorized personnel are permitted to access the Hospital Administrator account and perform activities on behalf of the institution."
    },
    {
      "title": "4. Doctor Information",
      "content": "The hospital agrees that all doctor profiles, registration numbers, and signature records submitted to the platform belong to licensed medical professionals employed or authorized by the institution."
    },
    {
      "title": "5. Patient Privacy",
      "content": "The hospital agrees to obtain appropriate consent before uploading patient information and shall comply with applicable privacy and data protection regulations."
    },
    {
      "title": "6. Verification Process",
      "content": "The hospital understands that every emergency case and supporting document may undergo administrative and automated verification before publication. Submission of an emergency case does not guarantee approval."
    },
    {
      "title": "7. Emergency Case Responsibility",
      "content": "The hospital accepts full responsibility for the accuracy of the patient's medical condition, estimated treatment expenses, and fundraising requirements published through the platform."
    },
    {
      "title": "8. Misuse of the Platform",
      "content": "The hospital shall not upload forged documents, duplicate emergency cases, misleading medical information, or fraudulent fundraising requests. Violation of this policy may result in permanent account suspension."
    },
    {
      "title": "9. Account Approval",
      "content": "Hospital registration remains inactive until reviewed and approved by the Super Administrator. The platform reserves the right to reject any registration that fails verification."
    },
    {
      "title": "10. Modification of Terms",
      "content": "MedAidConnect reserves the right to update these Terms and Conditions when necessary. Continued use of the platform after such updates constitutes acceptance of the revised terms."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Terms and Conditions", style: AppTextStyles.h3),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hospital Agreement",
                      style: AppTextStyles.h1.copyWith(color: AppColors.darkGold),
                    ).animate().fadeIn().moveY(begin: 10, end: 0),
                    const SizedBox(height: 12),
                    Text(
                      "Please read the following terms carefully before registering your healthcare institution on MedAidConnect. By selecting 'I Agree', you acknowledge that you have read, understood, and accepted these terms.",
                      style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary, height: 1.5),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 32),
                    
                    ..._terms.asMap().entries.map((entry) {
                      return _buildTermCard(entry.value['title']!, entry.value['content']!, entry.key);
                    }).toList(),
                    
                    const SizedBox(height: 24),
                    
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGold.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primaryGold.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Declaration:",
                            style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.bold, color: AppColors.darkGold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "The hospital certifies that all information, documents, and emergency cases submitted through MedAidConnect are genuine and accurate. The institution accepts full responsibility for any false, misleading, or fraudulent information uploaded to the platform.",
                            style: AppTextStyles.bodyMd.copyWith(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            
            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => setState(() => _isAccepted = !_isAccepted),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _isAccepted,
                          onChanged: (val) => setState(() => _isAccepted = val!),
                          activeColor: AppColors.primaryGold,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        Expanded(
                          child: Text(
                            "I have read and agree to the Terms and Conditions.",
                            style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isAccepted 
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterHospitalScreen()),
                            );
                          } 
                        : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        disabledBackgroundColor: AppColors.textHint.withOpacity(0.3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: Text(
                        "Continue Registration",
                        style: AppTextStyles.button.copyWith(
                          color: _isAccepted ? Colors.white : AppColors.textMuted,
                        ),
                      ),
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

  Widget _buildTermCard(String title, String content, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyLg.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (150 + (index * 50)).ms).moveX(begin: -10, end: 0);
  }
}
