import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme Controller for managing Light, Dark, and Sleep themes with persistence
class ThemeController extends GetxController {
  static ThemeController get to => Get.find();
  
  // Current theme mode
  final _themeMode = AppThemeMode.light.obs;
  
  // Theme mode getter
  AppThemeMode get themeMode => _themeMode.value;
  
  // Icon for current theme
  IconData get themeIcon {
    switch (_themeMode.value) {
      case AppThemeMode.light:
        return Icons.light_mode_rounded;
      case AppThemeMode.dark:
        return Icons.dark_mode_rounded;
      case AppThemeMode.sleep:
        return Icons.bedtime_rounded;
    }
  }
  
  // Display name for current theme
  String get themeDisplayName {
    switch (_themeMode.value) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.sleep:
        return 'Sleep';
    }
  }
  
  @override
  void onInit() {
    super.onInit();
    _loadThemeFromStorage();
  }
  
  /// Load theme from local storage
  Future<void> _loadThemeFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString('app_theme_mode');
      if (savedTheme != null) {
        _themeMode.value = AppThemeMode.fromString(savedTheme);
        _updateTheme();
      }
    } catch (e) {
      // Fallback to light theme
      _themeMode.value = AppThemeMode.light;
    }
  }
  
  /// Save theme to local storage
  Future<void> _saveThemeToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_theme_mode', _themeMode.value.name);
    } catch (e) {
      // Ignore storage errors
    }
  }
  
  /// Cycle through themes: Light -> Dark -> Sleep -> Light
  void cycleTheme() {
    switch (_themeMode.value) {
      case AppThemeMode.light:
        _themeMode.value = AppThemeMode.dark;
        break;
      case AppThemeMode.dark:
        _themeMode.value = AppThemeMode.sleep;
        break;
      case AppThemeMode.sleep:
        _themeMode.value = AppThemeMode.light;
        break;
    }
    _saveThemeToStorage();
    _updateTheme();
  }
  
  /// Set specific theme
  void setTheme(AppThemeMode mode) {
    _themeMode.value = mode;
    _saveThemeToStorage();
    _updateTheme();
  }
  
  /// Get current ThemeMode for Flutter
  /// Always returns Dark mode as per requirement
  ThemeMode get flutterThemeMode {
    return ThemeMode.dark; // Force dark mode only
  }
  
  /// Get theme data for current theme
  ThemeData get currentThemeData {
    switch (_themeMode.value) {
      case AppThemeMode.light:
        return AppTheme.lightTheme;
      case AppThemeMode.dark:
        return AppTheme.darkTheme;
      case AppThemeMode.sleep:
        return AppTheme.sleepTheme;
    }
  }
  
  /// Check if sleep mode is active
  bool get isSleepMode => _themeMode.value == AppThemeMode.sleep;
  
  /// Update the app theme
  void _updateTheme() {
    // Force rebuild to apply custom theme data
    update();
  }
  
  /// Check if current theme is dark
  bool get isDark => _themeMode.value == AppThemeMode.dark || _themeMode.value == AppThemeMode.sleep;
  
  /// Check if current theme is sleep mode
  bool get isSleep => _themeMode.value == AppThemeMode.sleep;
  
  /// Get primary color for current theme
  Color get primaryColor => AppTheme.getPrimaryColor(flutterThemeMode);
  
  /// Get secondary color for current theme
  Color get secondaryColor => AppTheme.getSecondaryColor(flutterThemeMode);
  
  /// Get chart palette for current theme
  List<Color> get chartPalette => AppTheme.getChartPalette(flutterThemeMode);
  
  /// Get primary gradient for current theme
  LinearGradient get primaryGradient => AppTheme.getPrimaryGradient(flutterThemeMode);
}

// Note: ThemeSelectorDropdown is now defined in lib/web/components/theme_selector.dart
// This file uses the one from theme_selector.dart to avoid duplication
