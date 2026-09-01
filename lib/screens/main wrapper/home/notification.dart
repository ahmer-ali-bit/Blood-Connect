import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/model/notification_items.dart';
import 'package:blood_connect/providers/profile/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Provider yahin screen ke andar attach hai — `main.dart` mein kuch
/// register karne ki zarurat nahi.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NotificationProvider>.value(
      // `.value` zaroori hai — `create:` lagane se screen band hote hi
      // singleton dispose ho jayega.
      value: NotificationProvider.instance,
      child: const _NotificationView(),
    );
  }
}

class _NotificationView extends StatefulWidget {
  const _NotificationView();

  @override
  State<_NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<_NotificationView> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final provider = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Column(
          children: [
            // ─────────────── Header ───────────────
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.03,
                vertical: 8,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: provider.allItems.isEmpty ? null : _showMenu,
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // ─────────────── Filters: All | Unread ───────────────
            if (provider.allItems.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      isSelected: provider.filter == NotificationFilter.all,
                      onTap: () => provider.setFilter(NotificationFilter.all),
                    ),
                    const SizedBox(width: 10),
                    _FilterChip(
                      label: 'Unread',
                      isSelected: provider.filter == NotificationFilter.unread,
                      onTap: () =>
                          provider.setFilter(NotificationFilter.unread),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
            ],

            const Divider(height: 1, color: AppColors.borderGrey),

            // ─────────────── List / Empty state ───────────────
            Expanded(
              child: provider.items.isEmpty
                  ? _EmptyState(
                      isUnreadFilter:
                          provider.filter == NotificationFilter.unread,
                      hasNotifications: provider.allItems.isNotEmpty,
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.04,
                        vertical: 8,
                      ),
                      itemCount: provider.items.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.borderGrey),
                      itemBuilder: (context, index) {
                        final item = provider.items[index];
                        return _NotificationTile(
                          item: item,
                          onTap: () => provider.markAsRead(item.id),
                          onLongPress: () => provider.toggleRead(item.id),
                          onDelete: () {
                            provider.removeById(item.id);
                            _showUndoSnackBar();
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

  /// Clear all — confirm dialog ke sath, kyunke ye undo nahi ho sakta.
  Future<void> _confirmClearAll() async {
    final provider = context.read<NotificationProvider>();
    if (provider.allItems.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Clear all notifications?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Ye action wapas nahi ho sakta.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: AppColors.primaryRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final count = provider.allItems.length;
    provider.clearAll();
    _showSnackBar('$count notification(s) cleared');
  }

  /// Single delete — undo ke sath.
  void _showUndoSnackBar() {
    if (!mounted) return;

    final provider = context.read<NotificationProvider>();

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Notification deleted'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: provider.undoRemove,
          ),
        ),
      );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showMenu() {
    final provider = context.read<NotificationProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderGrey,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(
                  Icons.done_all_rounded,
                  color: AppColors.primaryRed,
                ),
                title: const Text('Mark all as read'),
                onTap: () {
                  provider.markAllAsRead();
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.mark_email_unread_outlined,
                  color: AppColors.primaryRed,
                ),
                title: const Text('Mark all as unread'),
                onTap: () {
                  provider.markAllAsUnread();
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_sweep_outlined,
                  color: AppColors.primaryRed,
                ),
                title: const Text('Clear all'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmClearAll();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

// ────────────────────────── Filter chip ──────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryRed : AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryRed : AppColors.borderGrey,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ────────────────────────── Notification tile ──────────────────────────

class _NotificationTile extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;

  const _NotificationTile({
    required this.item,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Dismissible(
      key: ValueKey('dismiss_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.primaryRed,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        color: item.isRead
            ? AppColors.backgroundWhite
            : AppColors.lightRed.withValues(alpha: 0.12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.01,
                vertical: 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon tile
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.type.softBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item.type.icon,
                      color: item.type.color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Text content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: item.isRead
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (!item.isRead) ...[
                              const SizedBox(width: 6),
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Time ago
                  Text(
                    item.timeAgo,
                    style: TextStyle(
                      fontSize: 11,
                      color: item.isRead
                          ? AppColors.textSecondary
                          : AppColors.primaryRed,
                      fontWeight: item.isRead
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────────────── Empty state ──────────────────────────

class _EmptyState extends StatelessWidget {
  final bool isUnreadFilter;
  final bool hasNotifications;

  const _EmptyState({
    required this.isUnreadFilter,
    required this.hasNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final String title;
    final String subtitle;

    if (!hasNotifications) {
      title = 'No notifications yet';
      subtitle = 'Blood requests, donations aur updates yahan aayengi.';
    } else if (isUnreadFilter) {
      title = 'All caught up!';
      subtitle = 'Koi unread notification nahi hai.';
    } else {
      title = 'Nothing here';
      subtitle = 'Yahan koi notification nahi mila.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.lightRed.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 38,
                color: AppColors.primaryRed,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
