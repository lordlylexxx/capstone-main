import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/app_theme_controller.dart';
import 'package:mycapstone_project/web/components/corporate_sidebar.dart';
import 'package:mycapstone_project/web/components/kpi_card.dart';
import 'package:mycapstone_project/web/components/notification_badge.dart';
import 'package:mycapstone_project/web/components/notification_panel.dart';
import 'package:mycapstone_project/web/checkup.dart';
import 'package:mycapstone_project/web/health_metrics.dart';
import 'package:mycapstone_project/web/analytics.dart';
import 'package:mycapstone_project/web/prenatal.dart';
import 'package:mycapstone_project/web/Immunization.dart';
import 'package:mycapstone_project/web/patient.dart';
import 'package:mycapstone_project/web/communicable.dart';
import 'package:mycapstone_project/web/non-communicable.dart';
import 'package:mycapstone_project/web/Mortality.dart';
import 'package:mycapstone_project/web/login.dart';
import 'package:mycapstone_project/web/database_helper.dart';
import 'package:mycapstone_project/web/prenatal_database_helper.dart';
import 'package:mycapstone_project/web/immunization_database_helper.dart';
import 'package:mycapstone_project/web/patient_database_helper.dart';

class HomePage extends StatefulWidget {
  final dynamic user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseHelper _checkupHelper = DatabaseHelper.instance;
  final PrenatalDatabaseHelper _prenatalHelper = PrenatalDatabaseHelper.instance;
  final ImmunizationDatabaseHelper _immunizationHelper = ImmunizationDatabaseHelper.instance;
  final PatientDatabaseHelper _patientHelper = PatientDatabaseHelper.instance;

  int _totalPatients = 0;
  int _checkupsThisMonth = 0;
  int _prenatalRecords = 0;
  int _immunizationRecords = 0;
  bool _isLoadingMetrics = true;
  
  // Notification panel visibility
  bool _showNotifications = false;

  // Safe getter for user name to prevent null errors
  String get _userName {
    try {
      if (widget.user == null) return 'User';
      if (widget.user is User) {
        return widget.user.email?.split('@').first ?? 'User';
      }
      if (widget.user is Map) {
        return widget.user['email']?.toString().split('@').first ?? 'User';
      }
      return 'User';
    } catch (e) {
      return 'User';
    }
  }

  // Safe getter for user email
  String? get _userEmail {
    try {
      if (widget.user == null) return null;
      if (widget.user is User) {
        return widget.user.email;
      }
      if (widget.user is Map) {
        return widget.user['email']?.toString();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    if (!mounted) return;
    setState(() => _isLoadingMetrics = true);

    try {
      final patients = await _patientHelper.getAllRecords();
      final checkups = await _checkupHelper.getAllRecords();
      final prenatal = await _prenatalHelper.getAllRecords();
      final immunizations = await _immunizationHelper.getAllRecords();

      final now = DateTime.now();
      final checkupsThisMonth = checkups.where((record) {
        try {
          final date = DateTime.parse(record['datetime'] ?? '');
          return date.year == now.year && date.month == now.month;
        } catch (e) {
          return false;
        }
      }).length;

      if (!mounted) return;
      setState(() {
        _totalPatients = patients.length;
        _checkupsThisMonth = checkupsThisMonth;
        _prenatalRecords = prenatal.length;
        _immunizationRecords = immunizations.length;
        _isLoadingMetrics = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMetrics = false);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final primaryColor = AppTheme.getPrimaryColor(isDark ? ThemeMode.dark : ThemeMode.light);
    final secondaryColor = AppTheme.getSecondaryColor(isDark ? ThemeMode.dark : ThemeMode.light);

    return Scaffold(
      backgroundColor: AppTheme.mandatoryBackground,
      body: Row(
        children: [
          CorporateSidebar(
            activePage: 'dashboard',
            userName: _userName,
            userEmail: _userEmail,
            userRole: 'Administrator',
            onDashboard: () {},
            onCheckups: () => Get.to(() => const CheckUpPage()),
            onHealthMetrics: () => Get.to(() => const HealthMetricsPage()),
            onAnalytics: () => Get.to(() => const AnalyticsPage()),
            onPrenatal: () => Get.to(() => const PrenatalPage()),
            onImmunization: () => Get.to(() => const ImmunizationPage()),
            onPatientRecords: () => Get.to(() => const PatientRecordPage()),
            onCommunicable: () => Get.to(() => const CommunicablePage()),
            onNonCommunicable: () => Get.to(() => const NonCommunicablePage()),
            onMortality: () => Get.to(() => const MortalityPage()),
            onLogout: () async {
              await Get.offAll(() => const Login());
            },
          ),

          Expanded(
            child: Column(
              children: [
                _buildTopBarWithNotifications(textPrimary),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        _buildHeader(context),
                        const SizedBox(height: 32),
                        
                        // Welcome Banner
                        _buildWelcomeBanner(
                          _getGreeting(), 
                          _userName, 
                          AppTheme.primaryAqua, 
                          AppTheme.secondaryIceBlue
                        ),
                        const SizedBox(height: 32),
                        // Key Performance Metrics Section
                        _buildSectionTitle('Key Performance Metrics', Icons.trending_up_rounded),
                        const SizedBox(height: 16),
                        _buildMetricsGrid(),
                        const SizedBox(height: 32),
                        // Quick Actions Section
                        _buildSectionTitle('Quick Actions', Icons.flash_on_rounded),
                        const SizedBox(height: 16),
                        _buildQuickActionsGrid(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryAqua.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppTheme.primaryAqua,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar(Color textPrimary) {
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryAqua.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.dashboard_rounded, color: AppTheme.primaryAqua, size: 28),
          ),
          const SizedBox(width: 16),
          Text(
            'Healthcare Dashboard',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          _buildTopBarButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh Data',
            onPressed: _loadMetrics,
          ),
          _buildTopBarButton(
            icon: Icons.notifications_outlined,
            tooltip: 'Notifications',
            onPressed: () {},
          ),
          _buildTopBarButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildTopBarButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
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

  Widget _buildTopBarWithNotifications(Color textPrimary) {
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryAqua.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.dashboard_rounded, color: AppTheme.primaryAqua, size: 28),
          ),
          const SizedBox(width: 16),
          Text(
            'Healthcare Dashboard',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          // Refresh Button
          _buildTopBarButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh Data',
            onPressed: _loadMetrics,
          ),
          // Notifications Button with Badge and Dropdown
          _buildNotificationButton(),
          _buildTopBarButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildTopBarButton(
          icon: Icons.notifications_outlined,
          tooltip: 'Notifications',
          onPressed: () {
            setState(() {
              _showNotifications = !_showNotifications;
            });
          },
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
            child: GestureDetector(
              onTap: () {}, // Prevent click from closing
              child: NotificationPanel(
                onClose: () {
                  setState(() {
                    _showNotifications = false;
                  });
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryAqua, AppTheme.secondaryIceBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryAqua.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.dashboard_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Healthcare Management Dashboard',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Monitor patient data, track health metrics, and manage healthcare operations',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBanner(String greeting, String userName, Color primaryColor, Color secondaryColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, $userName!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Welcome to your Healthcare Management Dashboard',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildQuickStatChip(
                      icon: Icons.calendar_today,
                      label: DateTime.now().toString().split(' ')[0],
                    ),
                    const SizedBox(width: 12),
                    _buildQuickStatChip(
                      icon: Icons.access_time,
                      label: '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(
              'assets/bg2.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.medical_services,
                  color: Colors.white,
                  size: 32,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        StandardizedMetricCard(
          title: 'Total Patients',
          value: _isLoadingMetrics ? '...' : '$_totalPatients',
          subtitle: 'Registered in system',
          icon: Icons.people_rounded,
          color: AppTheme.primaryAqua,
        ),
        StandardizedMetricCard(
          title: 'Check-ups',
          value: _isLoadingMetrics ? '...' : '$_checkupsThisMonth',
          subtitle: 'Completed this month',
          icon: Icons.assignment_turned_in_rounded,
          color: AppTheme.secondaryIceBlue,
        ),
        StandardizedMetricCard(
          title: 'Prenatal Care',
          value: _isLoadingMetrics ? '...' : '$_prenatalRecords',
          subtitle: 'Active records',
          icon: Icons.pregnant_woman_rounded,
          color: AppTheme.warning,
        ),
        StandardizedMetricCard(
          title: 'Immunizations',
          value: _isLoadingMetrics ? '...' : '$_immunizationRecords',
          subtitle: 'Administered total',
          icon: Icons.vaccines_rounded,
          color: AppTheme.success,
        ),
      ],
    );
  }

  Widget _buildQuickActionsGrid() {
    final actions = [
      {'title': 'Add Patient', 'icon': Icons.person_add, 'color': AppTheme.primaryAqua, 'page': const PatientRecordPage()},
      {'title': 'Schedule Check-up', 'icon': Icons.calendar_month, 'color': AppTheme.secondaryIceBlue, 'page': const CheckUpPage()},
      {'title': 'View Analytics', 'icon': Icons.analytics, 'color': AppTheme.warning, 'page': const AnalyticsPage()},
      {'title': 'Health Metrics', 'icon': Icons.favorite, 'color': AppTheme.error, 'page': const HealthMetricsPage()},
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: actions.map((action) {
        return _buildActionCard(
          title: action['title'] as String,
          icon: action['icon'] as IconData,
          color: action['color'] as Color,
          onTap: () => Get.to(action['page'] as Widget),
        );
      }).toList(),
    );
  }

  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return _StandardizedActionCard(
      title: title,
      icon: icon,
      color: color,
      onTap: onTap,
    );
  }
}

/// Standardized Action Card with hover effects
class _StandardizedActionCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StandardizedActionCard({
    required this.title,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  State<_StandardizedActionCard> createState() => _StandardizedActionCardState();
}

class _StandardizedActionCardState extends State<_StandardizedActionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: _isHovered ? widget.color.withOpacity(0.3) : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [widget.color, widget.color.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
