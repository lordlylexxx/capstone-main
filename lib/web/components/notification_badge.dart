import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/web/components/notification_service.dart';

/// Animated notification badge showing unread count
class NotificationBadge extends StatefulWidget {
  final double size;
  final Color? color;

  const NotificationBadge({
    super.key,
    this.size = 18,
    this.color,
  });

  @override
  State<NotificationBadge> createState() => _NotificationBadgeState();
}

class _NotificationBadgeState extends State<NotificationBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notificationService = NotificationService.to;

    return Obx(() {
      final count = notificationService.unreadCount;

      if (count == 0) {
        return const SizedBox.shrink();
      }

      // Trigger animation when count changes
      if (_controller.status != AnimationStatus.forward) {
        _controller.forward(from: 0);
      }

      return ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: widget.color ?? AppTheme.primaryAqua, // Changed from red to primaryAqua
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (widget.color ?? AppTheme.primaryAqua).withOpacity(0.4),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          constraints: BoxConstraints(
            minWidth: widget.size,
            minHeight: widget.size,
          ),
          child: Text(
            count > 99 ? '99+' : count.toString(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: widget.size * 0.65,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    });
  }
}

/// Notification bell icon with badge
class NotificationBell extends StatelessWidget {
  final VoidCallback onTap;
  final double iconSize;

  const NotificationBell({
    super.key,
    required this.onTap,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(
            Icons.notifications_outlined,
            size: iconSize,
          ),
          onPressed: onTap,
          tooltip: 'Notifications',
          color: Colors.white70,
        ),
        Positioned(
          right: 4,
          top: 4,
          child: NotificationBadge(
            size: 16,
            color: AppTheme.primaryAqua,
          ),
        ),
      ],
    );
  }
}

