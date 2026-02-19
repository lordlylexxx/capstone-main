import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/app_theme_controller.dart';

/// Theme Selector Widget - Positioned at bottom-left
/// Features gradient buttons for Light, Dark, and Sleep modes
/// Fixed: Uses Obx only for reactive parts to avoid GetX rebuild errors
class ThemeSelectorDropdown extends StatelessWidget {
  const ThemeSelectorDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    // Get theme colors directly without GetX to avoid unnecessary rebuilds
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark 
            ? Colors.white.withOpacity(0.1) 
            : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Wrap only the button that needs reactivity in Obx
          _buildThemeButtonObx(
            context: context,
            mode: AppThemeMode.light,
            icon: Icons.light_mode_rounded,
            label: 'Light',
          ),
          _buildThemeButtonObx(
            context: context,
            mode: AppThemeMode.dark,
            icon: Icons.dark_mode_rounded,
            label: 'Dark',
          ),
          _buildThemeButtonObx(
            context: context,
            mode: AppThemeMode.sleep,
            icon: Icons.bedtime_rounded,
            label: 'Sleep',
          ),
        ],
      ),
    );
  }

  // Individual theme button with Obx for proper reactivity
  Widget _buildThemeButtonObx({
    required BuildContext context,
    required AppThemeMode mode,
    required IconData icon,
    required String label,
  }) {
    return Obx(() {
      final controller = Get.find<ThemeController>();
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final isSelected = controller.themeMode == mode;
      final primaryColor = controller.primaryColor;
      
      return _buildThemeButton(
        context: context,
        mode: mode,
        icon: icon,
        label: label,
        isSelected: isSelected,
        onTap: () => controller.setTheme(mode),
        primaryColor: primaryColor,
      );
    });
  }

  Widget _buildThemeButton({
    required BuildContext context,
    required AppThemeMode mode,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required Color primaryColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      primaryColor,
                      primaryColor.withOpacity(0.7),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected 
                    ? Colors.white 
                    : (isDark ? Colors.white70 : Colors.black54),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact Theme Toggle - Single button that cycles through themes
/// Fixed: Uses Obx for proper reactivity without GetX rebuild errors
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap only the reactive button in Obx
    return Obx(() {
      final controller = Get.find<ThemeController>();
      
      return Tooltip(
        message: 'Current: ${controller.themeDisplayName}',
        child: InkWell(
          onTap: () => controller.cycleTheme(),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  controller.primaryColor,
                  controller.secondaryColor,
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: controller.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              controller.themeIcon,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    });
  }
}

/// Floating Theme Selector - For landing/login pages
class FloatingThemeSelector extends StatelessWidget {
  final String position; // 'bottom-left', 'bottom-right', 'top-right'
  
  const FloatingThemeSelector({
    super.key,
    this.position = 'bottom-left',
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.contains('left') ? 20 : null,
      right: position.contains('right') ? 20 : null,
      bottom: position.contains('bottom') ? 20 : null,
      top: position.contains('top') ? 20 : null,
      child: const ThemeSelectorDropdown(),
    );
  }
}

/// Theme Selector Card - Enhanced version with preview
/// Fixed: Uses Obx for proper reactivity without GetX rebuild errors
class ThemeSelectorCard extends StatelessWidget {
  const ThemeSelectorCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Get non-reactive theme values directly
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Obx(() {
      final controller = Get.find<ThemeController>();
      final primaryColor = controller.primaryColor;
      
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark 
              ? Colors.white.withOpacity(0.1) 
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette_rounded, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Choose Theme',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildThemeOption(
              context: context,
              mode: AppThemeMode.light,
              label: 'Light Mode',
              description: 'Clean and bright',
              icon: Icons.light_mode_rounded,
              isSelected: controller.themeMode == AppThemeMode.light,
              onTap: () => controller.setTheme(AppThemeMode.light),
              primaryColor: primaryColor,
            ),
            const SizedBox(height: 8),
            _buildThemeOption(
              context: context,
              mode: AppThemeMode.dark,
              label: 'Dark Mode',
              description: 'Easy on the eyes',
              icon: Icons.dark_mode_rounded,
              isSelected: controller.themeMode == AppThemeMode.dark,
              onTap: () => controller.setTheme(AppThemeMode.dark),
              primaryColor: primaryColor,
            ),
            const SizedBox(height: 8),
            _buildThemeOption(
              context: context,
              mode: AppThemeMode.sleep,
              label: 'Sleep Mode',
              description: 'Warm tones for night',
              icon: Icons.bedtime_rounded,
              isSelected: controller.themeMode == AppThemeMode.sleep,
              onTap: () => controller.setTheme(AppThemeMode.sleep),
              primaryColor: primaryColor,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required AppThemeMode mode,
    required String label,
    required String description,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color primaryColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    primaryColor.withOpacity(0.2),
                    primaryColor.withOpacity(0.05),
                  ],
                )
              : null,
          border: Border.all(
            color: isSelected 
                ? primaryColor 
                : (isDark ? Colors.white12 : Colors.black12),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected 
                    ? primaryColor 
                    : (isDark ? Colors.white10 : Colors.black12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black54),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black45,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: primaryColor, size: 20),
          ],
        ),
      ),
    );
  }
}
