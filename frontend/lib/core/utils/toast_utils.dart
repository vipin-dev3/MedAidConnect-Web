import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class ToastUtils {
  static void showSuccess(BuildContext context, String message) {
    _showToast(
      context,
      message,
      AppColors.success,
      Icons.check_circle_outline_rounded,
    );
  }

  static void showError(BuildContext context, String message) {
    _showToast(
      context,
      message,
      AppColors.danger,
      Icons.error_outline_rounded,
    );
  }

  static void showWarning(BuildContext context, String message) {
    _showToast(
      context,
      message,
      AppColors.warning,
      Icons.warning_amber_rounded,
    );
  }

  static void showInfo(BuildContext context, String message) {
    _showToast(
      context,
      message,
      AppColors.info,
      Icons.info_outline_rounded,
    );
  }

  static void _showToast(
    BuildContext context,
    String message,
    Color color,
    IconData icon,
  ) {
    final cleanMsg = _cleanMessage(message);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        duration: const Duration(seconds: 4),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTypeName(color),
                      style: AppTextStyles.label.copyWith(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cleanMsg,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
                icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _cleanMessage(String msg) {
    if (msg.contains("401") || msg.contains("validateStatus")) {
      return "Authentication failed. Please check your credentials.";
    }
    if (msg.contains("400") && msg.contains("Bad Request")) {
      return "Invalid request. Please check your inputs.";
    }
    if (msg.contains("Connection timeout")) {
      return "Connection timed out. Please check your internet.";
    }
    
    // Strip technical prefixes
    String cleaned = msg
      .replaceAll(RegExp(r'Exception: ', caseSensitive: false), '')
      .replaceAll(RegExp(r'DioException: ', caseSensitive: false), '')
      .replaceAll(RegExp(r'\[.*?\]: ', caseSensitive: false), '')
      .trim();

    if (cleaned.isEmpty) return "An unexpected error occurred.";
    
    // Capitalize first letter
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  static String _getTypeName(Color color) {
    if (color == AppColors.success) return "SUCCESS";
    if (color == AppColors.danger) return "ERROR";
    if (color == AppColors.warning) return "WARNING";
    if (color == AppColors.info) return "NOTICE";
    return "NOTIFICATION";
  }
}
