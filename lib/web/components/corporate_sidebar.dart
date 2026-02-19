import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/app_theme_controller.dart';

/// Corporate Sidebar with consistent layout across all pages
/// Features: Logo, user avatar, theme toggle, smooth animations
class CorporateSidebar extends StatefulWidget {
  final String? activePage;
  final String? userName;
  final String? userEmail;
  final String? userRole;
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

  const CorporateSidebar({
    super.key,
    this.activePage,
    this.userName,
    this.userEmail,
    this.userRole,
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
  });

  @override
  State<CorporateSidebar> createState() => _CorporateSidebarState();
}

class _CorporateSidebarState extends State<CorporateSidebar>
    with SingleTickerProviderStateMixin {
  bool _isCollapsed = false;
  late AnimationController _controller;
  late Animation<double> _widthAnimation;

  @override
  void initState() {
    super.initState();
    _isCollapsed = widget.isCollapsed;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _widthAnimation = Tween<double>(
      begin: 260,
      end: 80,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    if (_isCollapsed) _controller.value = 1.0;
  }

  void _toggleCollapse() {
    setState(() {
      _isCollapsed = !_isCollapsed;
    });
    if (_isCollapsed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get theme controller values using GetBuilder for proper scope
    // This ensures proper rebuilds when theme changes
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        final primaryColor = themeController.primaryColor;
        return _buildSidebarContent(context, isDark, primaryColor);
      },
    );
  }

  Widget _buildSidebarContent(BuildContext context, bool isDark, Color primaryColor) {
    return AnimatedBuilder(
      animation: _widthAnimation,
      builder: (context, child) {
        return Container(
          width: _widthAnimation.value,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Unified Dark Theme: Using darkDeepTeal (0xFF0A1F24) as base
              colors: [AppTheme.darkDeepTeal, AppTheme.darkDeepTeal.withOpacity(0.95)],
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(4, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildHeader(primaryColor),
              _buildCollapseButton(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _buildSectionTitle('MAIN MENU'),
                    _buildMenuItem(
                      icon: Icons.dashboard_rounded,
                      label: 'Dashboard',
                      isActive: widget.activePage == 'dashboard',
                      onTap: widget.onDashboard ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.assignment_turned_in_rounded,
                      label: 'Check-ups',
                      isActive: widget.activePage == 'checkups',
                      onTap: widget.onCheckups ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.favorite_rounded,
                      label: 'Health Metrics',
                      isActive: widget.activePage == 'healthmetrics',
                      onTap: widget.onHealthMetrics ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.analytics_rounded,
                      label: 'Analytics',
                      isActive: widget.activePage == 'analytics',
                      onTap: widget.onAnalytics ?? () {},
                      primaryColor: primaryColor,
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle('PATIENT CARE'),
                    _buildMenuItem(
                      icon: Icons.pregnant_woman_rounded,
                      label: 'Prenatal Care',
                      isActive: widget.activePage == 'prenatal',
                      onTap: widget.onPrenatal ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.vaccines_rounded,
                      label: 'Immunization',
                      isActive: widget.activePage == 'immunization',
                      onTap: widget.onImmunization ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.person_rounded,
                      label: 'Patient Records',
                      isActive: widget.activePage == 'patients',
                      onTap: widget.onPatientRecords ?? () {},
                      primaryColor: primaryColor,
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle('DISEASE TRACKING'),
                    _buildMenuItem(
                      icon: Icons.coronavirus_rounded,
                      label: 'Communicable',
                      isActive: widget.activePage == 'communicable',
                      onTap: widget.onCommunicable ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.health_and_safety_rounded,
                      label: 'Non-Communicable',
                      isActive: widget.activePage == 'noncommunicable',
                      onTap: widget.onNonCommunicable ?? () {},
                      primaryColor: primaryColor,
                    ),
                    _buildMenuItem(
                      icon: Icons.analytics_outlined,
                      label: 'Mortality',
                      isActive: widget.activePage == 'mortality',
                      onTap: widget.onMortality ?? () {},
                      primaryColor: primaryColor,
                    ),
                  ],
                ),
              ),
              _buildLogoutButton(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.3),
            primaryColor.withOpacity(0.1),
          ],
        ),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            width: _isCollapsed ? 50 : 70,
            height: _isCollapsed ? 50 : 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primaryColor, width: 2),
              color: Colors.white,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/bg2.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.medical_services,
                    color: primaryColor,
                    size: _isCollapsed ? 24 : 32,
                  );
                },
              ),
            ),
          ),
          if (!_isCollapsed) ...[
            const SizedBox(height: 12),
            Text(
              'Smart Health',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.userName ?? 'User',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (widget.userRole != null) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.userRole!,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildCollapseButton() {
    return Padding(
      padding: const EdgeInsets.all(12),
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
                _isCollapsed ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                color: Colors.white,
                size: 20,
              ),
              if (!_isCollapsed) ...[
                const SizedBox(width: 8),
                const Text(
                  'Collapse',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    if (_isCollapsed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required Color primaryColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              vertical: 12,
              horizontal: _isCollapsed ? 8 : 12,
            ),
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      colors: [
                        primaryColor.withOpacity(0.2),
                        primaryColor.withOpacity(0.05),
                      ],
                    )
                  : null,
              borderRadius: BorderRadius.circular(10),
              border: Border(
                left: BorderSide(
                  color: isActive ? primaryColor : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: _isCollapsed 
                  ? MainAxisAlignment.center 
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: isActive ? primaryColor : Colors.white.withOpacity(0.7),
                  size: 20,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      ),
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
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onLogout ?? () {},
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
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
                const Icon(Icons.logout_rounded, color: Colors.white, size: 18),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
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
