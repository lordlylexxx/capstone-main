import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';

/// Unified Sidebar Component with Responsive Support
/// Collapses on smaller screens, expands on larger screens
/// Features smooth expand/collapse animations
class UnifiedSidebar extends StatefulWidget {
  final String? activePage;
  final String? userName;
  final String? userEmail;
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
  final bool isCollapsed;
  final ValueChanged<bool>? onCollapseChanged;

  const UnifiedSidebar({
    super.key,
    this.activePage,
    this.userName,
    this.userEmail,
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
    this.isCollapsed = false,
    this.onCollapseChanged,
  });

  @override
  State<UnifiedSidebar> createState() => _UnifiedSidebarState();
}

class _UnifiedSidebarState extends State<UnifiedSidebar>
    with SingleTickerProviderStateMixin {
  late bool _isCollapsed;
  late AnimationController _animationController;
  late Animation<double> _widthAnimation;
  late Animation<double> _contentAnimation;

  @override
  void initState() {
    super.initState();
    _isCollapsed = widget.isCollapsed;
    
    // Setup animation controller for smooth sidebar transitions
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    
    _widthAnimation = Tween<double>(
      begin: widget.isCollapsed 
          ? AppTheme.sidebarCollapsedWidth 
          : AppTheme.sidebarExpandedWidth,
      end: widget.isCollapsed 
          ? AppTheme.sidebarExpandedWidth 
          : AppTheme.sidebarCollapsedWidth,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _contentAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    if (!widget.isCollapsed) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(UnifiedSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCollapsed != widget.isCollapsed) {
      _isCollapsed = widget.isCollapsed;
      if (_isCollapsed) {
        _animationController.reverse();
      } else {
        _animationController.forward();
      }
    }
  }

  void _toggleCollapse() {
    setState(() {
      _isCollapsed = !_isCollapsed;
    });
    
    // Animate the sidebar width
    if (_isCollapsed) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    
    widget.onCollapseChanged?.call(_isCollapsed);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // User data is now passed via widget parameters instead of GetX
    final userName = 'User'; // Default name
    
    // Get theme-aware colors - Use mandatory background for consistency
    final sidebarBg = AppTheme.mandatoryBackground;
    final primaryColor = AppTheme.primaryAqua;

    // Calculate target width based on animation
    final targetWidth = _isCollapsed 
        ? AppTheme.sidebarCollapsedWidth 
        : AppTheme.sidebarExpandedWidth;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final currentWidth = _isCollapsed
            ? AppTheme.sidebarCollapsedWidth + 
              (AppTheme.sidebarExpandedWidth - AppTheme.sidebarCollapsedWidth) * _animationController.value
            : AppTheme.sidebarExpandedWidth - 
              (AppTheme.sidebarExpandedWidth - AppTheme.sidebarCollapsedWidth) * (1 - _animationController.value);
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: currentWidth,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                sidebarBg,
                sidebarBg.withOpacity(0.95),
              ],
            ),
            boxShadow: AppTheme.elevatedShadow,
          ),
          child: Column(
            children: [
              // User Profile Header
              _buildUserHeader(widget.userName ?? 'User', widget.userEmail, primaryColor),
              
              // Collapse Toggle
              _buildCollapseToggle(),
              
              const SizedBox(height: 8),
              
              // Main Menu Section
              if (!_isCollapsed && _animationController.value > 0.5) 
                FadeTransition(
                  opacity: _contentAnimation,
                  child: _buildSectionHeader('MAIN MENU'),
                ),
              
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                  children: [
                    _buildSidebarItem(
                      icon: Icons.dashboard_rounded,
                      label: 'Dashboard',
                      isActive: widget.activePage == 'dashboard',
                      onTap: widget.onDashboard ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.assignment_turned_in_rounded,
                      label: 'Check-ups',
                      isActive: widget.activePage == 'checkups',
                      onTap: widget.onCheckups ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.favorite_rounded,
                      label: 'Health Metrics',
                      isActive: widget.activePage == 'healthmetrics',
                      onTap: widget.onHealthMetrics ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.analytics_rounded,
                      label: 'Analytics',
                      isActive: widget.activePage == 'analytics',
                      onTap: widget.onAnalytics ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    
                    if (!_isCollapsed && _animationController.value > 0.5) ...[
                      const SizedBox(height: 4),
                      FadeTransition(
                        opacity: _contentAnimation,
                        child: _buildSectionHeader('PATIENT CARE'),
                      ),
                    ],
                    
                    _buildSidebarItem(
                      icon: Icons.pregnant_woman_rounded,
                      label: 'Prenatal Care',
                      isActive: widget.activePage == 'prenatal',
                      onTap: widget.onPrenatal ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.vaccines_rounded,
                      label: 'Immunization',
                      isActive: widget.activePage == 'immunization',
                      onTap: widget.onImmunization ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.person_rounded,
                      label: 'Patient Records',
                      isActive: widget.activePage == 'patients',
                      onTap: widget.onPatientRecords ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    
                    if (!_isCollapsed && _animationController.value > 0.5) ...[
                      const SizedBox(height: 8),
                      FadeTransition(
                        opacity: _contentAnimation,
                        child: _buildSectionHeader('DISEASE TRACKING'),
                      ),
                    ],
                    
                    _buildSidebarItem(
                      icon: Icons.coronavirus_rounded,
                      label: 'Communicable',
                      isActive: widget.activePage == 'communicable',
                      onTap: widget.onCommunicable ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.health_and_safety_rounded,
                      label: 'Non-Communicable',
                      isActive: widget.activePage == 'noncommunicable',
                      onTap: widget.onNonCommunicable ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                    _buildSidebarItem(
                      icon: Icons.analytics_outlined,
                      label: 'Mortality',
                      isActive: widget.activePage == 'mortality',
                      onTap: widget.onMortality ?? () {},
                      isCollapsed: _isCollapsed,
                    ),
                  ],
                ),
              ),
              
              // Logout Button
              _buildLogoutButton(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserHeader(String userName, String? email, Color primaryColor) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: _isCollapsed ? 12.0 : 20.0,
        horizontal: _isCollapsed ? 8.0 : 16.0,
      ),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: Column(
        children: [
          // Avatar - smaller when collapsed
          Container(
            width: _isCollapsed ? 40 : 60,
            height: _isCollapsed ? 40 : 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/bg2.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: _isCollapsed ? 20 : 35,
                      color: primaryColor,
                    ),
                  );
                },
              ),
            ),
          ),
          if (!_isCollapsed) ...[
            const SizedBox(height: 10),
            Text(
              userName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              email ?? '',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
                letterSpacing: 0.3,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            // Online Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _OnlineIndicator(),
                  SizedBox(width: 8),
                  Text(
                    'Online',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCollapseToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _toggleCollapse,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isCollapsed 
                      ? Icons.chevron_right_rounded 
                      : Icons.chevron_left_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Collapse',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
            decoration: BoxDecoration(
              color: AppTheme.lightPrimary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String label,
    bool isActive = false,
    required VoidCallback onTap,
    required bool isCollapsed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: Colors.white.withOpacity(0.08),
          splashColor: AppTheme.lightPrimary.withOpacity(0.2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              vertical: 10, 
              horizontal: isCollapsed ? 8 : 12,
            ),
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      colors: [
                        AppTheme.lightPrimary.withOpacity(0.15),
                        AppTheme.lightPrimary.withOpacity(0.05),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: isActive ? AppTheme.lightPrimary : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: isCollapsed 
                  ? MainAxisAlignment.center 
                  : MainAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppTheme.lightPrimary.withOpacity(0.15)
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    color: isActive
                        ? AppTheme.lightPrimary
                        : Colors.white.withOpacity(0.8),
                    size: 18,
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : Colors.white.withOpacity(0.8),
                        fontSize: 12.5,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onLogout ?? () async {
            // Sign out logic here
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: _isCollapsed ? 10 : 10, 
              horizontal: _isCollapsed ? 8 : 12,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE53935), Color(0xFFC62828)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: _isCollapsed 
                  ? MainAxisAlignment.center 
                  : MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.logout_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Online status indicator widget
class _OnlineIndicator extends StatelessWidget {
  const _OnlineIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.greenAccent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent,
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

