import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/web/components/sidebar.dart';

/// Unified Page Wrapper Component with Responsive Support
/// Provides consistent layout with sidebar and top bar across all pages
/// Includes theme selector in top bar and responsive collapse behavior
class PageWrapper extends StatefulWidget {
  final String title;
  final String? activePage;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showSidebar;
  final bool showTopBar;
  
  // Navigation callbacks
  final VoidCallback? onDashboard;
  final VoidCallback? onCheckups;
  final VoidCallback? onHealthMetrics;
  final VoidCallback? onAnalytics;
  final VoidCallback? onPrenatal;
  final VoidCallback? onImmunization;
  final VoidCallback? onPatientRecords;
  final VoidCallback? onCommunicable;
  final VoidCallback? onNonCommunicable;
  final VoidCallback? onMortality;
  final VoidCallback? onLogout;

  const PageWrapper({
    super.key,
    required this.title,
    this.activePage,
    required this.child,
    this.actions,
    this.floatingActionButton,
    this.showSidebar = true,
    this.showTopBar = true,
    this.onDashboard,
    this.onCheckups,
    this.onHealthMetrics,
    this.onAnalytics,
    this.onPrenatal,
    this.onImmunization,
    this.onPatientRecords,
    this.onCommunicable,
    this.onNonCommunicable,
    this.onMortality,
    this.onLogout,
  });

  @override
  State<PageWrapper> createState() => _PageWrapperState();
}

class _PageWrapperState extends State<PageWrapper> {
  bool _isSidebarCollapsed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Auto-collapse sidebar on smaller screens
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < AppTheme.breakpointTablet && !_isSidebarCollapsed) {
      setState(() {
        _isSidebarCollapsed = true;
      });
    } else if (screenWidth >= AppTheme.breakpointTablet && _isSidebarCollapsed) {
      setState(() {
        _isSidebarCollapsed = false;
      });
    }
  }

  void _toggleSidebar() {
    setState(() {
      _isSidebarCollapsed = !_isSidebarCollapsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = ResponsiveHelper.getScreenSize(context);
    final isMobile = screenSize == ScreenSize.mobile;
    final isTablet = screenSize == ScreenSize.tablet;
    
    // Determine if sidebar should be shown
    final showSidebar = widget.showSidebar && !isMobile;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          // Sidebar
          if (showSidebar)
            UnifiedSidebar(
              activePage: widget.activePage,
              isCollapsed: _isSidebarCollapsed,
              onCollapseChanged: (collapsed) {
                setState(() {
                  _isSidebarCollapsed = collapsed;
                });
              },
              onDashboard: widget.onDashboard,
              onCheckups: widget.onCheckups,
              onHealthMetrics: widget.onHealthMetrics,
              onAnalytics: widget.onAnalytics,
              onPrenatal: widget.onPrenatal,
              onImmunization: widget.onImmunization,
              onPatientRecords: widget.onPatientRecords,
              onCommunicable: widget.onCommunicable,
              onNonCommunicable: widget.onNonCommunicable,
              onMortality: widget.onMortality,
              onLogout: widget.onLogout,
            ),
          
          // Main Content Area
          Expanded(
            child: Column(
              children: [
                // Top Bar
                if (widget.showTopBar) 
                  _buildTopBar(context, screenSize),
                
                // Page Content
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return widget.floatingActionButton != null
                          ? Stack(
                              children: [
                                _buildContent(constraints),
                                Positioned(
                                  right: AppTheme.spacingL,
                                  bottom: AppTheme.spacingL,
                                  child: widget.floatingActionButton!,
                                ),
                              ],
                            )
                          : _buildContent(constraints);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, ScreenSize screenSize) {
    // Use mandatory background for consistency with sidebar and page background
    final topBarColor = AppTheme.mandatoryBackground;
    final textColor = Colors.white; // White text for visibility on dark background
    
    final showSidebarToggle = widget.showSidebar && screenSize != ScreenSize.mobile;

    return Container(
      height: AppTheme.topBarHeight,
      padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getContentPadding(context)),
      decoration: BoxDecoration(
        color: topBarColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Sidebar toggle button
          if (showSidebarToggle)
            IconButton(
              icon: Icon(
                _isSidebarCollapsed 
                    ? Icons.menu_rounded 
                    : Icons.menu_open_rounded,
              ),
              onPressed: _toggleSidebar,
              color: textColor,
              tooltip: _isSidebarCollapsed ? 'Expand sidebar' : 'Collapse sidebar',
            ),
          
          // Title
          Text(
            widget.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const Spacer(),
          
          // Custom actions
          if (widget.actions != null) ...widget.actions!,
          
          // Notifications - visible icon
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
            color: Colors.white70,  // White for visibility
            iconSize: 28,
            tooltip: 'Notifications',
          ),
          
          // Settings - visible icon
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
            color: Colors.white70,  // White for visibility
            iconSize: 28,
            tooltip: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BoxConstraints constraints) {
    final padding = ResponsiveHelper.getContentPadding(context);
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: widget.child,
    );
  }
}

/// Helper mixin for pages to get navigation callbacks
mixin PageNavigationMixin<T extends StatefulWidget> on State<T> {
  /// Override these in your page to provide navigation
  void navigateToDashboard();
  void navigateToCheckups();
  void navigateToHealthMetrics();
  void navigateToAnalytics();
  void navigateToPrenatal();
  void navigateToImmunization();
  void navigateToPatientRecords();
  void navigateToCommunicable();
  void navigateToNonCommunicable();
  void navigateToMortality();
}

