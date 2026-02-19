import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Notification Model
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;
  String? actionId;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.type = NotificationType.info,
    this.isRead = false,
    this.actionId,
  });

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }
}

enum NotificationType {
  info,
  warning,
  error,
  success,
}

/// Notification Service - manages global notification state
class NotificationService extends GetxService {
  static NotificationService get to => Get.find();

  final _notifications = <NotificationItem>[].obs;
  final _unreadCount = 0.obs;

  List<NotificationItem> get notifications => _notifications;
  int get unreadCount => _unreadCount.value;

  @override
  void onInit() {
    super.onInit();
    _loadSampleNotifications();
  }

  void _loadSampleNotifications() {
    // Sample notifications for demo
    final now = DateTime.now();
    addNotification(
      title: 'New Patient Record',
      message: 'A new patient record has been added to the system.',
      type: NotificationType.info,
      timestamp: now.subtract(const Duration(minutes: 5)),
    );
    addNotification(
      title: 'Check-up Reminder',
      message: 'You have 3 upcoming check-ups scheduled for today.',
      type: NotificationType.warning,
      timestamp: now.subtract(const Duration(hours: 1)),
    );
    addNotification(
      title: 'Analytics Report Ready',
      message: 'Your monthly analytics report is now available.',
      type: NotificationType.success,
      timestamp: now.subtract(const Duration(hours: 3)),
    );
    addNotification(
      title: 'Immunization Due',
      message: '5 patients have immunization due this week.',
      type: NotificationType.warning,
      timestamp: now.subtract(const Duration(days: 1)),
    );
  }

  void addNotification({
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    DateTime? timestamp,
    String? actionId,
  }) {
    final notification = NotificationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
      timestamp: timestamp ?? DateTime.now(),
      actionId: actionId,
    );
    _notifications.insert(0, notification);
    _updateUnreadCount();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      _notifications.refresh();
      _updateUnreadCount();
    }
  }

  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    _notifications.refresh();
    _updateUnreadCount();
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    _updateUnreadCount();
  }

  void clearAll() {
    _notifications.clear();
    _updateUnreadCount();
  }

  void _updateUnreadCount() {
    _unreadCount.value = _notifications.where((n) => !n.isRead).length;
  }

  Color getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return const Color(0xFF2196F3);
      case NotificationType.warning:
        return const Color(0xFFFF9800);
      case NotificationType.error:
        return const Color(0xFFD32F2F);
      case NotificationType.success:
        return const Color(0xFF4CAF50);
    }
  }

  IconData getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return Icons.info_outline;
      case NotificationType.warning:
        return Icons.warning_amber_outlined;
      case NotificationType.error:
        return Icons.error_outline;
      case NotificationType.success:
        return Icons.check_circle_outline;
    }
  }
}

