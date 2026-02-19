import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/web/components/notification_badge.dart';
import 'package:mycapstone_project/web/components/notification_panel.dart';

/// Reusable notification overlay button with badge and dropdown panel.
/// This widget provides standardized notification UI across all pages.
class NotificationOverlayButton extends StatefulWidget {
  final double iconSize;
  final Color? iconColor;
  final double panelWidth;
  final double panelMaxHeight;

  const NotificationOverlayButton({
    super.key,
    this.iconSize = 28,
    this.iconColor,
    this.panelWidth = 380,
    this.panelMaxHeight = 500,
  });

  @override
  State<NotificationOverlayButton> createState() => _NotificationOverlayButtonState();
}

class _NotificationOverlayButtonState extends State<NotificationOverlayButton> {
  bool _showNotifications = false;

  void _toggleNotifications() {
    setState(() {
      _showNotifications = !_showNotifications;
    });
  }

  void _closeNotifications() {
    setState(() {
      _showNotifications = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Notification Bell Button
        IconButton(
          icon: Icon(
            Icons.notifications_outlined,
            size: widget.iconSize,
            color: widget.iconColor ?? AppTheme.mutedCoolGray,
          ),
          tooltip: 'Notifications',
          onPressed: _toggleNotifications,
        ),
        // Notification Badge
        Positioned(
          right: 2,
          top: 2,
          child: NotificationBadge(
            size: 16,
            color: const Color(0xFFE53935),
          ),
        ),
        // Notification Dropdown Panel (overlay)
        if (_showNotifications)
          Positioned(
            right: 0,
            top: 60,
            child: GestureDetector(
              onTap: () {}, // Prevent click from closing
              child: NotificationPanel(
                onClose: _closeNotifications,
              ),
            ),
          ),
      ],
    );
  }
}

/// Alternative version that can be placed inside a Stack widget for more positioning control.
/// Use this when you need to control the exact position of the panel.
class NotificationOverlay extends StatelessWidget {
  /// Whether the notification panel is visible
  final bool isVisible;

  /// Callback to close the notification panel
  final VoidCallback onClose;

  /// Callback to toggle the notification panel
  final VoidCallback onToggle;

  final double panelWidth;
  final double panelMaxHeight;

  const NotificationOverlay({
    super.key,
    required this.isVisible,
    required this.onClose,
    required this.onToggle,
    this.panelWidth = 380,
    this.panelMaxHeight = 500,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Notification Bell Button
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            size: 28,
            color: AppTheme.mutedCoolGray,
          ),
          tooltip: 'Notifications',
          onPressed: onToggle,
        ),
        // Notification Badge
        const Positioned(
          right: 2,
          top: 2,
          child: NotificationBadge(
            size: 16,
            color: Color(0xFFE53935),
          ),
        ),
        // Notification Dropdown Panel (overlay)
        if (isVisible)
          Positioned(
            right: 0,
            top: 60,
            child: GestureDetector(
              onTap: () {}, // Prevent click from closing
              child: NotificationPanel(
                onClose: onClose,
              ),
            ),
          ),
      ],
    );
  }
}

