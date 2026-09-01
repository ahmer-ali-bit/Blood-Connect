import 'package:blood_connect/model/notification_items.dart';
import 'package:flutter/foundation.dart';

enum NotificationFilter { all, unread }

class NotificationProvider extends ChangeNotifier {
  // Private constructor — bahar se `NotificationProvider()` nahi ban sakta.
  NotificationProvider._() {
    _items.addAll(_dummyData());
  }

  static final NotificationProvider instance = NotificationProvider._();

  final List<NotificationItem> _items = [];

  NotificationFilter _filter = NotificationFilter.all;

  // Undo ke liye last deleted item yaad rakhte hain.
  NotificationItem? _lastRemoved;
  int _lastRemovedIndex = 0;

  // ───────────────────────── Getters ─────────────────────────

  NotificationFilter get filter => _filter;

  /// Sab notifications, naye pehle.
  List<NotificationItem> get allItems {
    final sorted = [..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  /// Active filter ke hisaab se list — UI isi ko use karta hai.
  List<NotificationItem> get items {
    if (_filter == NotificationFilter.unread) {
      return List.unmodifiable(allItems.where((e) => !e.isRead));
    }
    return allItems;
  }

  int get unreadCount => _items.where((e) => !e.isRead).length;

  bool get hasUnread => unreadCount > 0;

  bool get isEmpty => _items.isEmpty;

  bool get canUndo => _lastRemoved != null;

  // ───────────────────────── Actions ─────────────────────────

  void setFilter(NotificationFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void markAsRead(String id) => _setRead(id, true);

  void markAsUnread(String id) => _setRead(id, false);

  void toggleRead(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(isRead: !_items[index].isRead);
    notifyListeners();
  }

  void markAllAsRead() {
    if (!hasUnread) return;
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }

  void markAllAsUnread() {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: false);
    }
    notifyListeners();
  }

  /// Ek notification delete karta hai aur undo ke liye yaad rakhta hai.
  NotificationItem? removeById(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return null;

    _lastRemoved = _items.removeAt(index);
    _lastRemovedIndex = index;
    notifyListeners();
    return _lastRemoved;
  }

  void undoRemove() {
    final item = _lastRemoved;
    if (item == null) return;

    _items.insert(_lastRemovedIndex.clamp(0, _items.length), item);
    _lastRemoved = null;
    notifyListeners();
  }

  void clearAll() {
    if (_items.isEmpty) return;
    _items.clear();
    _lastRemoved = null;
    notifyListeners();
  }

  /// Naya notification aane par (FCM / socket / API polling se) call karein.
  void addNotification(NotificationItem item) {
    _items.insert(0, item);
    notifyListeners();
  }

  /// Backend se poori list refresh karne ke liye.
  void setAll(List<NotificationItem> list) {
    _items
      ..clear()
      ..addAll(list);
    notifyListeners();
  }

  void _setRead(String id, bool value) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1 || _items[index].isRead == value) return;
    _items[index] = _items[index].copyWith(isRead: value);
    notifyListeners();
  }

  // ─────────────────────── Dummy data ────────────────────────
  // Baad mein isko API / Firestore call se replace kar dein.

  static List<NotificationItem> _dummyData() {
    final now = DateTime.now();

    return [
      NotificationItem(
        id: 'n1',
        title: 'Blood request near you',
        message: 'O+ blood required in your area.',
        createdAt: now.subtract(const Duration(minutes: 2)),
        type: NotificationType.bloodRequest,
        isRead: false,
      ),
      NotificationItem(
        id: 'n2',
        title: 'Request accepted',
        message: 'Your blood request has been accepted.',
        createdAt: now.subtract(const Duration(hours: 1)),
        type: NotificationType.requestAccepted,
        isRead: false,
      ),
      NotificationItem(
        id: 'n3',
        title: 'Donation successful',
        message: 'Thank you for your donation.',
        createdAt: now.subtract(const Duration(days: 2)),
        type: NotificationType.donationSuccess,
        isRead: false,
      ),
      NotificationItem(
        id: 'n4',
        title: 'Awareness Campaign',
        message: 'Join our blood donation camp.',
        createdAt: now.subtract(const Duration(days: 3)),
        type: NotificationType.awareness,
        isRead: true,
      ),
      NotificationItem(
        id: 'n5',
        title: 'New donor registered',
        message: 'Welcome to BloodConnect family!',
        createdAt: now.subtract(const Duration(days: 5)),
        type: NotificationType.newDonor,
        isRead: true,
      ),
    ];
  }
}
