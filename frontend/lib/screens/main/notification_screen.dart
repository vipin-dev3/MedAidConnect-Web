import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/notification_model.dart';
import '../../services/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationService _service = NotificationService();
  late Future<List<NotificationModel>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _notificationsFuture = _service.getNotifications();
  }

  void _refresh() {
    setState(() {
      _notificationsFuture = _service.getNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Notifications", style: AppTextStyles.h3),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _service.markAllAsRead().then((_) => _refresh());
            },
            child: Text("Mark all read", style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<NotificationModel>>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error loading notifications", style: AppTextStyles.bodyMd));
          }

          final notifications = snapshot.data ?? [];

          if (notifications.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            color: AppColors.primaryGold,
            child: ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) => _buildNotificationCard(notifications[index], index),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.primaryGold.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications_none_rounded, size: 64, color: AppColors.primaryGold.withOpacity(0.3)),
          ),
          const SizedBox(height: 24),
          Text("No Notifications Yet", style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            "We'll notify you when there's an update\non your donations or new cases.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildNotificationCard(NotificationModel notification, int index) {
    final bool isUnread = !notification.isRead;

    return InkWell(
      onTap: () {
        if (isUnread) {
          _service.markAsRead(notification.id).then((_) => _refresh());
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isUnread ? Colors.white : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isUnread ? AppColors.primaryGold.withOpacity(0.1) : Colors.black.withOpacity(0.03),
            width: 1,
          ),
          boxShadow: isUnread ? [
            BoxShadow(
              color: AppColors.primaryGold.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8),
            )
          ] : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUnread ? AppColors.primaryGold.withOpacity(0.1) : AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconForTitle(notification.title),
                color: isUnread ? AppColors.primaryGold : AppColors.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTextStyles.bodyLg.copyWith(
                            fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                            color: isUnread ? AppColors.textPrimary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppColors.primaryGold, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: isUnread ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _formatTime(notification.createdAt),
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).moveX(begin: 10, end: 0);
  }

  IconData _getIconForTitle(String title) {
    title = title.toLowerCase();
    if (title.contains("emergency") || title.contains("case")) return Icons.emergency_rounded;
    if (title.contains("donation") || title.contains("payment")) return Icons.volunteer_activism_rounded;
    if (title.contains("pool")) return Icons.waves_rounded;
    if (title.contains("verified")) return Icons.verified_user_rounded;
    return Icons.notifications_active_rounded;
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) return "${difference.inMinutes}m ago";
    if (difference.inHours < 24) return "${difference.inHours}h ago";
    return DateFormat('dd MMM, hh:mm a').format(date);
  }
}
