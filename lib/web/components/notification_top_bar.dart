import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/web/components/notification_badge.dart';
import 'package:mycapstone_project/web/components/notification_panel.dart';

/// Reusable top bar with notification dropdown
/// Use this in any page to get the notification functionality
class NotificationTopBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final IconData? leadingIcon;
  final List<Widget>? actions;
  final VoidCallback? onSettingsPressed;

  const NotificationTopBar({
    super.key,
    required this.title,
    this.leadingIcon,
    this.actions,
    this.onSettingsPressed,
  });

  @override
  State<NotificationTopBar> createState() => _NotificationTopBarState();

  @override
  Size get preferredSize => const Size.fromHeight(70);
}

class _NotificationTopBarState extends State<NotificationTopBar> {
  bool _showNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: AppTheme.mandatoryBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border(
          bottom: BorderSide(
            color: AppTheme.primaryAqua.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Leading Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryAqua.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              widget.leadingIcon ?? Icons.dashboard_rounded,
              color: AppTheme.primaryAqua,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          // Title
          Text(
            widget.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          // Custom Actions
          if (widget.actions != null) ...widget.actions!,
          // Refresh Button
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {},
            tooltip: 'Refresh',
            color: Colors.white70,
            iconSize: 24,
          ),
          const SizedBox(width: 8),
          // Notifications Button with Badge and Dropdown
          _buildNotificationButton(),
          const SizedBox(width: 8),
          // Settings Button
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: widget.onSettingsPressed ?? () {},
            tooltip: 'Settings',
            color: Colors.white70,
            iconSize: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            setState(() {
              _showNotifications = !_showNotifications;
            });
          },
          color: Colors.white70,
          iconSize: 28,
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
        // Notification Dropdown Panel
        if (_showNotifications)
          Positioned(
            right: 0,
            top: 60,
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2A47),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryAqua.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: NotificationPanel(
                  onClose: () {
                    setState(() {
                      _showNotifications = false;
                    });
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Compact notification icon button for adding to existing top bars
class NotificationIconButton extends StatefulWidget {
  final double iconSize;
  final Color? iconColor;

  const NotificationIconButton({
    super.key,
    this.iconSize = 24,
    this.iconColor,
  });

  @override
  State<NotificationIconButton> createState() => _NotificationIconButtonState();
}

class _NotificationIconButtonState extends State<NotificationIconButton> {
  bool _showNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(
            Icons.notifications_outlined,
            size: widget.iconSize,
            color: widget.iconColor ?? Colors.white70,
          ),
          onPressed: () {
            setState(() {
              _showNotifications = !_showNotifications;
            });
          },
          tooltip: 'Notifications',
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
        // Notification Dropdown Panel
        if (_showNotifications)
          Positioned(
            right: 0,
            top: 60,
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2A47),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryAqua.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: NotificationPanel(
                  onClose: () {
                    setState(() {
                      _showNotifications = false;
                    });
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

