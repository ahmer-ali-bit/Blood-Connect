import 'package:flutter/material.dart';

/// Notification ka type — icon aur color isi se decide hote hain.
enum NotificationType {
  bloodRequest,
  requestAccepted,
  donationSuccess,
  awareness,
  newDonor,
  general,
}

/// Type ke hisaab se icon + color mapping (mockup ke rangon se match karta hai).
extension NotificationTypeX on NotificationType {
  IconData get icon {
    switch (this) {
      case NotificationType.bloodRequest:
        return Icons.notifications_active_rounded;
      case NotificationType.requestAccepted:
      case NotificationType.donationSuccess:
      case NotificationType.awareness:
      case NotificationType.newDonor:
        return Icons.notifications_rounded;
      case NotificationType.general:
        return Icons.notifications_none_rounded;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.bloodRequest:
        return const Color(0xFFE53935); // red
      case NotificationType.requestAccepted:
        return const Color(0xFF1E88E5); // blue
      case NotificationType.donationSuccess:
        return const Color(0xFF2E9E5B); // green
      case NotificationType.awareness:
        return const Color(0xFFEF5350); // soft red
      case NotificationType.newDonor:
        return const Color(0xFF5E35B1); // indigo
      case NotificationType.general:
        return const Color(0xFF757575); // grey
    }
  }

  /// Icon ke peeche ka halka background.
  Color get softBg => color.withValues(alpha: 0.12);

  static NotificationType fromKey(String? key) {
    return NotificationType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => NotificationType.general,
    );
  }
}

@immutable
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationType type;
  final bool isRead;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.type = NotificationType.general,
    this.isRead = false,
  });

  NotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? createdAt,
    NotificationType? type,
    bool? isRead,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }

  /// "2m ago", "1h ago", "2d ago" — mockup jaisa relative time.
  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  /// Backend / FCM payload se object banane ke liye.
  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      type: NotificationTypeX.fromKey(json['type']?.toString()),
      isRead: json['isRead'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'type': type.name,
      'isRead': isRead,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationItem &&
      other.id == id &&
      other.isRead == isRead &&
      other.title == title;

  @override
  int get hashCode => Object.hash(id, isRead, title);
}
