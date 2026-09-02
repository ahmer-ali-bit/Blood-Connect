import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/notification_provider.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Uses global singleton instance
    return const _NotificationView();
  }
}

class _NotificationView extends StatelessWidget {
  const _NotificationView();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final provider = NotificationProvider.instance;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: height * 0.01),

            // 🔹 Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  // Mark all read
                  AnimatedBuilder(
                    animation: provider,
                    builder: (context, _) {
                      final hasUnread = provider.unreadCount > 0;
                      return IconButton(
                        onPressed: hasUnread ? provider.markAllAsRead : null,
                        icon: Icon(
                          Icons.done_all_rounded,
                          color: hasUnread
                              ? AppColors.primaryRed
                              : AppColors.borderGrey,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.02),

            // 🔹 Live List
            Expanded(
              child: AnimatedBuilder(
                animation: provider,
                builder: (context, _) {
                  if (provider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryRed,
                      ),
                    );
                  }

                  final notifications = provider.notifications;

                  if (notifications.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 60,
                            color: AppColors.textHint,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No notifications yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: notifications.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.borderGrey,
                    ),
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      return _NotificationTile(
                        notification: notif,
                        timeFormatted: provider.formatTime(notif['createdAt']),
                        onTap: () {
                          if (notif['isRead'] == false) {
                            provider.markAsRead(notif['id']);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final Map<String, dynamic> notification;
  final String timeFormatted;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.timeFormatted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isRead = notification['isRead'] ?? true;
    final String type = notification['type'] ?? 'info';

    Color bgColor = AppColors.backgroundWhite;
    Color iconBgColor = const Color(0xFFEFF6FF); // light blue
    Color iconColor = const Color(0xFF3B82F6); // blue
    IconData icon = Icons.info_outline_rounded;

    if (type == 'urgent' || type == 'campaign') {
      iconBgColor = AppColors.lightRed;
      iconColor = AppColors.primaryRed;
      icon = Icons.notifications_active_rounded;
    } else if (type == 'success') {
      iconBgColor = AppColors.availableBg;
      iconColor = AppColors.availableText;
      icon = Icons.check_circle_outline_rounded;
    }

    if (!isRead) {
      bgColor = AppColors.lightRed.withValues(
        alpha: 0.2,
      ); // Unread row highlight
    }

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.05,
            vertical: width * 0.04,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: width * 0.12,
                width: width * 0.12,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: width * 0.06),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['title'] ?? '',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification['subtitle'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: isRead
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: width * 0.02),
              Text(
                timeFormatted,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
