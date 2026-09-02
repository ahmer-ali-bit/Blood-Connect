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

  // Track already-seen notification IDs to avoid duplicate popups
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
        // 🟢 Show LOCAL POPUP for NEW notifications
        if (_firstLoadDone) {
          for (final notif in list) {
            final id = notif['id']?.toString() ?? '';
            if (id.isNotEmpty && !_shownIds.contains(id)) {
              _shownIds.add(id);

              // Show popup only for unread new items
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
          // First load — just track IDs, don't show popup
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
