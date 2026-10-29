import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/notification_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _NotificationView();
  }
}

class _NotificationView extends StatelessWidget {
  const _NotificationView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = NotificationProvider.instance;

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: height * 0.015),

            // Header Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: width * 0.048,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),

                  // Action buttons container (Mark read + Delete all)
                  AnimatedBuilder(
                    animation: provider,
                    builder: (context, _) {
                      final hasNotifications =
                          provider.notifications.isNotEmpty;
                      final hasUnread = provider.unreadCount > 0;

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 1. Mark all read button
                          IconButton(
                            onPressed: hasUnread
                                ? provider.markAllAsRead
                                : null,
                            icon: Icon(
                              Icons.done_all_rounded,
                              color: hasUnread
                                  ? AppColors.primaryRed
                                  : AppColors.borderGrey,
                              size: width * 0.055,
                            ),
                            tooltip: 'Mark all read',
                          ),

                          // 2. Clear all notifications button (Trash sweep)
                          IconButton(
                            onPressed: hasNotifications
                                ? () => provider.clearAllNotifications(context)
                                : null,
                            icon: Icon(
                              Icons.delete_sweep_rounded,
                              color: hasNotifications
                                  ? AppColors.primaryRed
                                  : AppColors.borderGrey,
                              size: width * 0.055,
                            ),
                            tooltip: 'Clear all',
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.02),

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
                        children: [
                          Container(
                            padding: EdgeInsets.all(width * 0.04),
                            decoration: BoxDecoration(
                              color: AppColors.lightRed.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.notifications_off_outlined,
                              size: width * 0.12,
                              color: AppColors.primaryRed.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.02),
                          Text(
                            'No notifications yet',
                            style: TextStyle(
                              fontSize: width * 0.04,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: height * 0.006),
                          Text(
                            'You\'ll see alerts for urgent requests\nand updates here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.03,
                              color: AppColors.textSecondary,
                              height: 1.4,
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
                        onDeleteTap: () {
                          provider.deleteNotification(notif['id']);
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
  final VoidCallback onDeleteTap; // ✅ Delete Callback Added

  const _NotificationTile({
    required this.notification,
    required this.timeFormatted,
    required this.onTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;
    final bool isRead = notification['isRead'] ?? true;
    final String type = notification['type'] ?? 'info';

    Color bgColor = AppColors.backgroundWhite;
    Color iconBgColor = const Color(0xFFEFF6FF);
    Color iconColor = const Color(0xFF3B82F6);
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
      bgColor = AppColors.lightRed.withValues(alpha: 0.12); // Modern tint
    }

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.05,
            vertical: width * 0.035,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Badge
              Container(
                height: width * 0.11,
                width: width * 0.11,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(width * 0.03),
                ),
                child: Icon(icon, color: iconColor, size: width * 0.055),
              ),
              SizedBox(width: width * 0.035),

              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['title'] ?? '',
                      style: TextStyle(
                        fontSize: width * 0.036,
                        fontWeight: isRead ? FontWeight.w500 : FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification['subtitle'] ?? '',
                      style: TextStyle(
                        fontSize: width * 0.031,
                        color: isRead
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: width * 0.02),

              // Time + Delete Actions Container
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    timeFormatted,
                    style: TextStyle(
                      fontSize: width * 0.028,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // ✅ Small Trash icon for individual notification deletion
                  GestureDetector(
                    onTap: onDeleteTap,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
