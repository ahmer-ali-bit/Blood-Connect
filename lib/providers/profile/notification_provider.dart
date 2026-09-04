import 'dart:async';
import 'package:blood_connect/services/local_notification_service.dart';
import 'package:blood_connect/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  StreamSubscription? _sub;
  StreamSubscription? _authSub;

  final Set<String> _shownIds = {};
  bool _firstLoadDone = false;

  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isLoading => _isLoading;

  int get unreadCount =>
      _notifications.where((n) => n['isRead'] == false).length;

  static final NotificationProvider instance = NotificationProvider._internal();

  NotificationProvider._internal() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _sub?.cancel();
        _sub = null;
        _notifications = [];
        _isLoading = false;
        _shownIds.clear();
        _firstLoadDone = false;
        notifyListeners();
      } else {
        _listen();
      }
    });
  }

  void _listen() {
    if (FirebaseAuth.instance.currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    _sub?.cancel();
    _sub = NotificationService.streamMyNotifications().listen(
      (list) {
        if (_firstLoadDone) {
          for (final notif in list) {
            final id = notif['id']?.toString() ?? '';
            if (id.isNotEmpty && !_shownIds.contains(id)) {
              _shownIds.add(id);

              if (notif['isRead'] == false) {
                LocalNotificationService.showNotification(
                  title: notif['title']?.toString() ?? 'Blood Connect',
                  body: notif['subtitle']?.toString() ?? '',
                  type: notif['type']?.toString() ?? 'info',
                );
              }
            }
          }
        } else {
          for (final notif in list) {
            final id = notif['id']?.toString() ?? '';
            if (id.isNotEmpty) _shownIds.add(id);
          }
          _firstLoadDone = true;
        }

        _notifications = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _notifications = [];
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  void markAsRead(String id) {
    NotificationService.markAsRead(id);
  }

  void markAllAsRead() {
    NotificationService.markAllAsRead();
  }

  // ══════════════════════════════════════════════
  // 🗑️ DELETE SINGLE NOTIFICATION (Wipeout from Firestore)
  // ══════════════════════════════════════════════
  Future<void> deleteNotification(String id) async {
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(id)
          .delete();
      _shownIds.remove(id); // Clean from alert cache
      debugPrint('Notification deleted successfully: $id');
    } catch (e) {
      debugPrint('Delete notification error: $e');
    }
  }

  // ══════════════════════════════════════════════
  // 🧹 CLEAR ALL NOTIFICATIONS (Batch delete)
  // ══════════════════════════════════════════════
  Future<void> clearAllNotifications(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Show Confirmation Dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All?'),
        content: const Text(
          'Are you sure you want to delete all notifications permanently?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    _isLoading = true;
    notifyListeners();

    try {
      final query = await FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: user.uid)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (final doc in query.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      _shownIds.clear(); // Clear all popup ids tracking
      debugPrint('All notifications cleared successfully for uid: ${user.uid}');
    } catch (e) {
      debugPrint('Clear all notifications error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String formatTime(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final d = timestamp.toDate();
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    }
    return 'Just now';
  }

  @override
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
