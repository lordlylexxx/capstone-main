import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app_theme.dart';

/// Unified Top Bar Component
/// Provides consistent top bar across all pages with dark theme styling
class UnifiedTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showNotifications;
  final bool showSettings;
  final IconData? icon;

  const UnifiedTopBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBackButton = false,
    this.onBackPressed,
    this.showNotifications = true,
    this.showSettings = true,
    this.icon,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppTheme.topBarHeight);

  @override
  Widget build(BuildContext context) {
    // Use the mandatory background color for consistency with sidebar
    final backgroundColor = AppTheme.mandatoryBackground;
    final textColor = Colors.white; // White text for visibility on dark background
    final iconColor = AppTheme.primaryAqua;

    return Container(
      height: AppTheme.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        // Gradient for subtle visual distinction
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            backgroundColor,
            backgroundColor.withOpacity(0.95),
          ],
        ),
        // Enhanced shadow for depth
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border(
          bottom: BorderSide(
            color: AppTheme.primaryAqua.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button or leading widget
          if (showBackButton)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: onBackPressed ?? () => Get.back(),
              color: textColor,
              hoverColor: AppTheme.primaryAqua.withOpacity(0.1),
            )
          else if (leading != null)
            leading!,

          // Icon and Title
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryAqua.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
          ],

          // Title
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Spacer(),

          // Custom actions
          if (actions != null) ...actions!,

          // Notifications
          if (showNotifications)
            _buildNavButton(
              icon: Icons.notifications_outlined,
              onPressed: () => _showNotifications(context),
              tooltip: 'Notifications',
            ),

          // Settings
          if (showSettings)
            _buildNavButton(
              icon: Icons.settings_outlined,
              onPressed: () => _showSettings(context),
              tooltip: 'Settings',
            ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          hoverColor: AppTheme.primaryAqua.withOpacity(0.1),
          child: Container(
            padding: const EdgeInsets.all(10),
            child: Icon(
              icon,
              color: Colors.white70,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    Get.snackbar(
      'Notifications',
      'No new notifications',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showSettings(BuildContext context) {
    Get.snackbar(
      'Settings',
      'Settings panel coming soon',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

/// Simple top bar variant for pages without sidebar
class SimpleTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final IconData? icon;

  const SimpleTopBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = false,
    this.icon,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppTheme.topBarHeight);

  @override
  Widget build(BuildContext context) {
    final backgroundColor = AppTheme.mandatoryBackground;
    final textColor = Colors.white;
    final iconColor = AppTheme.primaryAqua;

    return Container(
      height: AppTheme.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        // Gradient for subtle visual distinction
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            backgroundColor,
            backgroundColor.withOpacity(0.95),
          ],
        ),
        // Enhanced shadow for depth
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border(
          bottom: BorderSide(
            color: AppTheme.primaryAqua.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (showBackButton)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => Get.back(),
              color: textColor,
            ),
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryAqua.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

