import 'package:flutter/material.dart';

/// Unified Healthcare Design System Theme
/// PHASE 1: Full Theme System with Light, Dark, and Sleep Modes

class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // ============ UNIFIED DARK THEME COLORS (Teal & White Palette) ============
  
  /// Dark Deep Teal - Main background for all pages and landing page
  /// This is the primary background color for the unified dark theme
  static const Color darkDeepTeal = Color(0xFF0A1F24);
  
  /// Primary Teal - For highlights, banners, buttons, top bar icons
  static const Color primaryTeal = Color(0xFF1ABC9C);
  
  /// Secondary Teal - For gradients, cards, hover effects
  static const Color secondaryTeal = Color(0xFF16A085);

  // ============ LEGACY COLOR CONSTANTS (for backward compatibility) ============
  
  /// Primary Aqua - Main brand color (legacy - maps to primaryTeal)
  static const Color primaryAqua = Color(0xFF1ABC9C);
  
  /// Secondary Ice Blue (legacy - maps to secondaryTeal)
  static const Color secondaryIceBlue = Color(0xFF16A085);
  
  /// Dark Deep Teal - Sidebar and headers (legacy)
  // static const Color darkDeepTeal = Color(0xFF0E2F34); // Moved above

  /// Muted Cool Gray - Secondary text
  static const Color mutedCoolGray = Color(0xFF8A8FA3);
  
  /// Light Off White - Background
  static const Color lightOffWhite = Color(0xFFF1F1EE);
  
  /// Sidebar Dark color
  static const Color sidebarDark = Color(0xFF0A1F24);

  /// Mandatory Background Color - Healthcare Dashboard
  /// This color should be used as the main background for all pages
  /// Updated to unified dark theme: Color(0xFF0A1F24)
  static const Color mandatoryBackground = Color(0xFF0A1F24);
  
  /// Background gradient for personality
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF16213d), // #16213d
      Color(0xFF1A1A2E), // Darker variant
      Color(0xFF0F3460),  // Blue accent
    ],
  );

  /// Glassmorphism/Blur effect constants
  static const double blurSigma = 10.0;
  static const double glassOpacity = 0.1;
  
  /// Card shadow (static const version for backward compatibility)
  /// Can be used with or without BuildContext
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  // ============ THEME MODE ENUM ============
  
  static ThemeMode get defaultThemeMode => ThemeMode.light;

  // ============ COLOR TOKENS - LIGHT MODE ============
  
  static const Color lightPrimary = Color(0xFF00A8B5);
  static const Color lightSecondary = Color(0xFF1E5A7A);
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0A1F24);
  static const Color lightTextSecondary = Color(0xFF546E7A);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE0E0E0);
  static const Color lightSidebar = Color(0xFF0E2F34);
  static const Color lightTopBar = Color(0xFFFFFFFF);

  // ============ COLOR TOKENS - DARK MODE ============
  
  static const Color darkPrimary = Color(0xFF26C6DA);
  static const Color darkSecondary = Color(0xFF4DD0E1);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0B0B0);
  static const Color darkCardBackground = Color(0xFF2C2C2C);
  static const Color darkBorder = Color(0xFF424242);
  static const Color darkSidebar = Color(0xFF1A1A1A);
  static const Color darkTopBar = Color(0xFF1E1E1E);

  // ============ COLOR TOKENS - SLEEP MODE (Warm/Night) ============
  
  static const Color sleepPrimary = Color(0xFFFFB74D);
  static const Color sleepSecondary = Color(0xFFFF8A65);
  static const Color sleepBackground = Color(0xFF1A1410);
  static const Color sleepSurface = Color(0xFF2D2420);
  static const Color sleepTextPrimary = Color(0xFFFFE0B2);
  static const Color sleepTextSecondary = Color(0xFFBCAAA4);
  static const Color sleepCardBackground = Color(0xFF3D302A);
  static const Color sleepBorder = Color(0xFF5D4037);
  static const Color sleepSidebar = Color(0xFF1A1410);
  static const Color sleepTopBar = Color(0xFF2D2420);

  // ============ COMMON COLORS (Same across all themes) ============
  
  /// Success - Green
  static const Color success = Color(0xFF4CAF50);
  
  /// Warning - Orange/Amber
  static const Color warning = Color(0xFFFF9800);
  
  /// Error - Red
  static const Color error = Color(0xFFD32F2F);
  
  /// Info - Blue
  static const Color info = Color(0xFF2196F3);
  
  /// Critical - Deep Orange
  static const Color critical = Color(0xFFD84315);
  
  /// Purple - For special actions
  static const Color purple = Color(0xFF7B1FA2);
  static const Color purpleLight = Color(0xFF9C27B0);

  // ============ CONDITION COLORS ============
  
  static const Color conditionControlled = Color(0xFF4CAF50);
  static const Color conditionNeedsMonitoring = Color(0xFFFFA726);
  static const Color conditionCritical = Color(0xFFD84315);
  static const Color conditionRecovering = Color(0xFF4CAF50);
  static const Color conditionUnderTreatment = Color(0xFF2196F3);

  // ============ CHART COLOR PALETTES ============
  
  static const List<Color> lightChartPalette = [
    Color(0xFF00A8B5),
    Color(0xFF1E5A7A),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFF9C27B0),
    Color(0xFFE91E63),
    Color(0xFF2196F3),
    Color(0xFF795548),
  ];

  static const List<Color> darkChartPalette = [
    Color(0xFF26C6DA),
    Color(0xFF4DD0E1),
    Color(0xFF81C784),
    Color(0xFFFFB74D),
    Color(0xFFBA68C8),
    Color(0xFFF06292),
    Color(0xFF64B5F6),
    Color(0xFFA1887F),
  ];

  static const List<Color> sleepChartPalette = [
    Color(0xFFFFB74D),
    Color(0xFFFF8A65),
    Color(0xFFA5D6A7),
    Color(0xFFFFCC80),
    Color(0xFFCE93D8),
    Color(0xFFF48FB1),
    Color(0xFF81D4FA),
    Color(0xFFBCAAA4),
  ];

  // ============ GRADIENTS ============
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [lightPrimary, lightSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkPrimaryGradient = LinearGradient(
    colors: [darkPrimary, darkSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sleepPrimaryGradient = LinearGradient(
    colors: [sleepPrimary, sleepSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sidebarGradient = LinearGradient(
    colors: [lightSidebar, Color(0xFF0E2F34)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============ SHADOWS ============
  
  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.15),
      blurRadius: 20,
      offset: const Offset(4, 0),
    ),
  ];

  // ============ BORDER RADIUS ============
  
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;

  // ============ SPACING ============
  
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // ============ DIMENSIONS ============
  
  static const double sidebarWidth = 260.0;
  static const double topBarHeight = 70.0;

  // ============ RESPONSIVE BREAKPOINTS ============
  
  /// Breakpoint for desktop: 1200px and above
  static const double breakpointDesktop = 1200.0;
  
  /// Breakpoint for tablet: 800px to 1200px
  static const double breakpointTablet = 800.0;
  
  /// Breakpoint for mobile: below 800px
  static const double breakpointMobile = 800.0;

  /// Sidebar width when expanded (desktop)
  static const double sidebarExpandedWidth = 260.0;
  
  /// Sidebar width when collapsed (tablet/mobile)
  static const double sidebarCollapsedWidth = 70.0;

  /// Top bar height
  static const double topBarHeightResponsive = 70.0;

  /// Grid columns for desktop (1200px+)
  static const int gridColumnsDesktop = 4;
  
  /// Grid columns for tablet (800-1200px)
  static const int gridColumnsTablet = 2;
  
  /// Grid columns for mobile (<800px)
  static const int gridColumnsMobile = 1;

  /// Content padding for desktop
  static const double contentPaddingDesktop = 32.0;
  
  /// Content padding for tablet
  static const double contentPaddingTablet = 24.0;
  
  /// Content padding for mobile
  static const double contentPaddingMobile = 16.0;

  // ============ THEME DATA CREATION ============
  
  /// Creates the Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: lightPrimary,
    scaffoldBackgroundColor: lightBackground,
    colorScheme: const ColorScheme.light(
      primary: lightPrimary,
      secondary: lightSecondary,
      surface: lightSurface,
      error: error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: lightTextPrimary,
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: lightTopBar,
      foregroundColor: lightTextPrimary,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: lightCardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLarge),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: lightTextPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: lightTextPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: lightTextPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: lightTextPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: lightTextSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: lightTextSecondary,
      ),
    ),
    iconTheme: const IconThemeData(
      color: lightTextSecondary,
    ),
    dividerTheme: const DividerThemeData(
      color: lightBorder,
      thickness: 1,
    ),
  );

  /// Creates the Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: darkPrimary,
    scaffoldBackgroundColor: darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: darkPrimary,
      secondary: darkSecondary,
      surface: darkSurface,
      error: error,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: darkTextPrimary,
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkTopBar,
      foregroundColor: darkTextPrimary,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: darkCardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLarge),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: darkTextPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: darkTextPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: darkTextPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: darkTextPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: darkTextSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: darkTextSecondary,
      ),
    ),
    iconTheme: const IconThemeData(
      color: darkTextSecondary,
    ),
    dividerTheme: const DividerThemeData(
      color: darkBorder,
      thickness: 1,
    ),
  );

  /// Creates the Sleep Theme (Warm/Night)
  static ThemeData sleepTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: sleepPrimary,
    scaffoldBackgroundColor: sleepBackground,
    colorScheme: const ColorScheme.dark(
      primary: sleepPrimary,
      secondary: sleepSecondary,
      surface: sleepSurface,
      error: error,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: sleepTextPrimary,
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: sleepTopBar,
      foregroundColor: sleepTextPrimary,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: sleepCardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLarge),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: sleepTextPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: sleepTextPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: sleepTextPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: sleepTextPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: sleepTextSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: sleepTextSecondary,
      ),
    ),
    iconTheme: const IconThemeData(
      color: sleepTextSecondary,
    ),
    dividerTheme: const DividerThemeData(
      color: sleepBorder,
      thickness: 1,
    ),
  );

  // ============ HELPER METHODS ============

  /// Get the primary color based on current theme mode
  static Color getPrimaryColor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return lightPrimary;
      case ThemeMode.dark:
        return darkPrimary;
      case ThemeMode.system:
        return lightPrimary;
    }
  }

  /// Get the secondary color based on current theme mode
  static Color getSecondaryColor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return lightSecondary;
      case ThemeMode.dark:
        return darkSecondary;
      case ThemeMode.system:
        return lightSecondary;
    }
  }

  /// Get chart palette based on current theme mode
  static List<Color> getChartPalette(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return lightChartPalette;
      case ThemeMode.dark:
        return darkChartPalette;
      case ThemeMode.system:
        return lightChartPalette;
    }
  }

  /// Get gradient based on current theme mode
  static LinearGradient getPrimaryGradient(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return primaryGradient;
      case ThemeMode.dark:
        return darkPrimaryGradient;
      case ThemeMode.system:
        return primaryGradient;
    }
  }
}

/// Extended ThemeMode enum to include Sleep mode
enum AppThemeMode {
  light,
  dark,
  sleep;

  String get displayName {
    switch (this) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.sleep:
        return 'Sleep';
    }
  }

  IconData get icon {
    switch (this) {
      case AppThemeMode.light:
        return Icons.light_mode_rounded;
      case AppThemeMode.dark:
        return Icons.dark_mode_rounded;
      case AppThemeMode.sleep:
        return Icons.bedtime_rounded;
    }
  }

  ThemeMode toThemeMode() {
    switch (this) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.sleep:
        return ThemeMode.dark; // Sleep uses dark theme base
    }
  }

  static AppThemeMode fromString(String value) {
    switch (value) {
      case 'light':
        return AppThemeMode.light;
      case 'dark':
        return AppThemeMode.dark;
      case 'sleep':
        return AppThemeMode.sleep;
      default:
        return AppThemeMode.light;
    }
  }
}

/// Sidebar Navigation Item Model
class SidebarItem {
  final IconData icon;
  final String label;
  final String? section;
  final VoidCallback onTap;
  final bool isActive;

  const SidebarItem({
    required this.icon,
    required this.label,
    this.section,
    required this.onTap,
    this.isActive = false,
  });
}

/// Default sidebar navigation items
class SidebarItems {
  SidebarItems._();

  static List<SidebarItem> mainMenu({
    required Function() onDashboard,
    required Function() onCheckups,
    required Function() onHealthMetrics,
    required Function() onAnalytics,
  }) {
    return [
      SidebarItem(
        icon: Icons.dashboard_rounded,
        label: 'Dashboard',
        onTap: onDashboard,
        isActive: true,
      ),
      SidebarItem(
        icon: Icons.assignment_turned_in_rounded,
        label: 'Check-ups',
        onTap: onCheckups,
      ),
      SidebarItem(
        icon: Icons.favorite_rounded,
        label: 'Health Metrics',
        onTap: onHealthMetrics,
      ),
      SidebarItem(
        icon: Icons.analytics_rounded,
        label: 'Analytics',
        onTap: onAnalytics,
      ),
    ];
  }

  static List<SidebarItem> patientCare({
    required Function() onPrenatal,
    required Function() onImmunization,
    required Function() onPatientRecords,
  }) {
    return [
      SidebarItem(
        icon: Icons.pregnant_woman_rounded,
        label: 'Prenatal Care',
        onTap: onPrenatal,
      ),
      SidebarItem(
        icon: Icons.vaccines_rounded,
        label: 'Immunization',
        onTap: onImmunization,
      ),
      SidebarItem(
        icon: Icons.person_rounded,
        label: 'Patient Records',
        onTap: onPatientRecords,
      ),
    ];
  }

  static List<SidebarItem> diseaseTracking({
    required Function() onCommunicable,
    required Function() onNonCommunicable,
    required Function() onMortality,
  }) {
    return [
      SidebarItem(
        icon: Icons.coronavirus_rounded,
        label: 'Communicable',
        onTap: onCommunicable,
      ),
      SidebarItem(
        icon: Icons.health_and_safety_rounded,
        label: 'Non-Communicable',
        onTap: onNonCommunicable,
      ),
      SidebarItem(
        icon: Icons.analytics_outlined,
        label: 'Mortality',
        onTap: onMortality,
      ),
    ];
  }
}

/// Responsive layout helper for determining screen size
class ResponsiveHelper {
  ResponsiveHelper._();

  /// Check if current screen is desktop (1200px+)
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= AppTheme.breakpointDesktop;
  }

  /// Check if current screen is tablet (800-1200px)
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= AppTheme.breakpointTablet && width < AppTheme.breakpointDesktop;
  }

  /// Check if current screen is mobile (<800px)
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < AppTheme.breakpointMobile;
  }

  /// Get current screen type
  static ScreenSize getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= AppTheme.breakpointDesktop) return ScreenSize.desktop;
    if (width >= AppTheme.breakpointTablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  /// Get grid columns based on screen size
  static int getGridColumns(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.desktop:
        return AppTheme.gridColumnsDesktop;
      case ScreenSize.tablet:
        return AppTheme.gridColumnsTablet;
      case ScreenSize.mobile:
        return AppTheme.gridColumnsMobile;
    }
  }

  /// Get content padding based on screen size
  static double getContentPadding(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.desktop:
        return AppTheme.contentPaddingDesktop;
      case ScreenSize.tablet:
        return AppTheme.contentPaddingTablet;
      case ScreenSize.mobile:
        return AppTheme.contentPaddingMobile;
    }
  }
}

/// Screen size enum
enum ScreenSize {
  desktop,
  tablet,
  mobile,
}

/// Responsive builder widget
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenSize size) builder;
  final Widget? desktop;
  final Widget? tablet;
  final Widget? mobile;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
    this.desktop,
    this.tablet,
    this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final size = ResponsiveHelper.getScreenSize(context);
    
    // If specific widgets are provided, return them
    switch (size) {
      case ScreenSize.desktop:
        return desktop ?? builder(context, size);
      case ScreenSize.tablet:
        return tablet ?? builder(context, size);
      case ScreenSize.mobile:
        return mobile ?? builder(context, size);
    }
  }
}

