import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mycapstone_project/web/database_helper.dart';
import 'package:mycapstone_project/web/login.dart';
import 'package:mycapstone_project/web/homepage.dart';
import 'package:mycapstone_project/web/checkup.dart';
import 'package:mycapstone_project/web/health_metrics.dart';
import 'package:mycapstone_project/web/Analytics.dart';
import 'package:mycapstone_project/web/prenatal.dart';
import 'package:mycapstone_project/web/Immunization.dart';
import 'package:mycapstone_project/web/patient.dart';
import 'package:mycapstone_project/web/non-communicable.dart';
import 'package:mycapstone_project/web/Mortality.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/web/components/corporate_sidebar.dart';
import 'package:mycapstone_project/web/components/disease_charts.dart';
import 'package:mycapstone_project/web/components/kpi_card.dart';

class CommunicablePage extends StatefulWidget {
  const CommunicablePage({super.key});

  @override
  State<CommunicablePage> createState() => _CommunicablePageState();
}

class _CommunicablePageState extends State<CommunicablePage> {
  // State variables for metrics
  int _activeCases = 0;
  Map<String, int> _diseaseTypes = {};
  double _controlRate = 0.0;
  bool _isLoadingMetrics = false;
  bool _isHoveredActiveCases = false;
  bool _isHoveredControlRate = false;

  // Search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Data from check-up database
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Map<String, dynamic>> _chronicCarePatients = [];
  List<Map<String, dynamic>> _filteredPatients = [];

  @override
  void initState() {
    super.initState();
    _dbHelper.startConnectivityListener();
    _loadMetrics();
    _loadPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMetrics() async {
    setState(() {
      _isLoadingMetrics = true;
    });

    try {
      // Load actual metrics from database
      final allRecords = await _dbHelper.getAllRecords();
      final communicableRecords = allRecords.where((record) {
        return record['diseaseType'] == 'Communicable';
      }).toList();

      // Calculate metrics
      final activeCases = communicableRecords.length;
      final completedCases = communicableRecords
          .where((r) => r['status'] == 'Completed')
          .length;
      final controlRate = activeCases > 0
          ? (completedCases / activeCases * 100)
          : 0.0;

      setState(() {
        _activeCases = activeCases;
        _diseaseTypes = {}; // Could parse from details if needed
        _controlRate = controlRate;
        _isLoadingMetrics = false;
      });
    } catch (e) {
      print('Error loading metrics: $e');
      setState(() {
        _isLoadingMetrics = false;
      });
    }
  }

  String _extractAge(String details) {
    final ageMatch = RegExp(r'Age: (\d+)').firstMatch(details);
    return ageMatch?.group(1) ?? 'N/A';
  }

  String _extractVital(String details, String vitalName) {
    final regex = RegExp('$vitalName: ([^,|]+)');
    final match = regex.firstMatch(details);
    return match?.group(1)?.trim() ?? 'N/A';
  }

  Future<void> _loadPatients() async {
    try {
      // Sync from Firebase first
      await _dbHelper.syncFromFirebase();

      // Load communicable disease records from check-up database
      final allRecords = await _dbHelper.getAllRecords();

      // Filter for communicable diseases only
      final communicableRecords = allRecords.where((record) {
        return record['diseaseType'] == 'Communicable';
      }).toList();

      setState(() {
        _chronicCarePatients = communicableRecords.map((record) {
          return {
            'id': record['id'] ?? '',
            'patientName': record['patient'] ?? 'Unknown',
            'age': _extractAge(record['details'] ?? ''),
            'gender': 'N/A',
            'condition': record['details'] ?? 'No details',
            'lastVisit': record['datetime']?.split(' ')[0] ?? 'N/A',
            'nextVisit': 'N/A',
            'currentStatus': record['status'] ?? 'Pending',
            'treatment': record['plan'] ?? 'No treatment plan',
            'bloodSugar': _extractVital(record['details'] ?? '', 'Temp'),
            'bloodPressure': _extractVital(record['details'] ?? '', 'BP'),
          };
        }).toList();
        _filteredPatients = List.from(_chronicCarePatients);
      });
    } catch (e) {
      print('Error loading patients: $e');
    }
  }

  void _filterPatients(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredPatients = List.from(_chronicCarePatients);
      } else {
        _filteredPatients = _chronicCarePatients.where((patient) {
          return patient['patientName'].toString().toLowerCase().contains(
                _searchQuery,
              ) ||
              patient['condition'].toString().toLowerCase().contains(
                _searchQuery,
              ) ||
              patient['currentStatus'].toString().toLowerCase().contains(
                _searchQuery,
              );
        }).toList();
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'stable':
      case 'controlled':
        return AppTheme.conditionControlled;
      case 'needs monitoring':
        return AppTheme.conditionNeedsMonitoring;
      case 'critical':
        return AppTheme.conditionCritical;
      default:
        return AppTheme.lightTextSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.email?.split('@')[0] ?? 'User';
    
    // Theme-aware colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    final secondaryIceBlue = isDark ? AppTheme.darkSecondary : AppTheme.lightSecondary;
    final darkDeepTeal = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final mutedCoolGray = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final lightOffWhite = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final sidebarDark = AppTheme.lightSidebar;

    return Scaffold(
      backgroundColor: AppTheme.mandatoryBackground,
      body: Row(
        children: [
          // Sidebar
          CorporateSidebar(
            activePage: 'communicable',
            userName: userName,
            userEmail: user?.email,
            userRole: 'Administrator',
            onDashboard: () => Get.to(() => HomePage(user: null)),
            onCheckups: () => Get.to(() => const CheckUpPage()),
            onHealthMetrics: () => Get.to(() => const HealthMetricsPage()),
            onAnalytics: () => Get.to(() => const AnalyticsPage()),
            onPrenatal: () => Get.to(() => const PrenatalPage()),
            onImmunization: () => Get.to(() => const ImmunizationPage()),
            onPatientRecords: () => Get.to(() => const PatientRecordPage()),
            onCommunicable: () {},
            onNonCommunicable: () => Get.to(() => const NonCommunicablePage()),
            onMortality: () => Get.to(() => const MortalityPage()),
            onLogout: () async {
              await FirebaseAuth.instance.signOut();
              Get.offAll(() => const Login());
            },
          ),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top Bar
                _buildTopBar(context),

                // Content Area
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await _loadMetrics();
                      await _loadPatients();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Chronic Care Overview Dashboard
                          _buildOverviewDashboard(),

                          const SizedBox(height: 20),

                          // Search Bar
                          _buildSearchBar(),

                          const SizedBox(height: 20),

                          // Patient Cards
                          _buildPatientCards(),

                          const SizedBox(height: 20),
                        ],
                      ),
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

  Widget _buildSidebar(BuildContext context, String userName) {
    final user = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    final secondaryIceBlue = isDark ? AppTheme.darkSecondary : AppTheme.lightSecondary;
    final sidebarDark = AppTheme.lightSidebar;
    
    return Container(
      width: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sidebarDark, sidebarDark.withOpacity(0.95)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryAqua, secondaryIceBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryAqua.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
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
                            size: 35,
                            color: primaryAqua,
                          ),
                        );
                      },
                    ),
                  ),
                ),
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
                  user?.email ?? '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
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
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Online',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: primaryAqua,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'MAIN MENU',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              children: [
                _buildSidebarItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  onTap: () => Get.to(() => HomePage(user: null)),
                ),
                _buildSidebarItem(
                  icon: Icons.assignment_turned_in_rounded,
                  label: 'Check-ups',
                  onTap: () => Get.to(() => const CheckUpPage()),
                ),
                _buildSidebarItem(
                  icon: Icons.favorite_rounded,
                  label: 'Health Metrics',
                  onTap: () => Get.to(() => const HealthMetricsPage()),
                ),
                _buildSidebarItem(
                  icon: Icons.analytics_rounded,
                  label: 'Analytics',
                  onTap: () => Get.to(() => const AnalyticsPage()),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 12,
                        decoration: BoxDecoration(
                          color: primaryAqua,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'PATIENT CARE',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildSidebarItem(
                  icon: Icons.pregnant_woman_rounded,
                  label: 'Prenatal Care',
                  onTap: () => Get.to(() => const PrenatalPage()),
                ),
                _buildSidebarItem(
                  icon: Icons.vaccines_rounded,
                  label: 'Immunization',
                  onTap: () => Get.to(() => const ImmunizationPage()),
                ),
                _buildSidebarItem(
                  icon: Icons.person_rounded,
                  label: 'Patient Records',
                  onTap: () => Get.to(() => const PatientRecordPage()),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 12,
                        decoration: BoxDecoration(
                          color: primaryAqua,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'DISEASE TRACKING',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildSidebarItem(
                  icon: Icons.coronavirus_rounded,
                  label: 'Communicable',
                  isActive: true,
                  onTap: () {},
                ),
                _buildSidebarItem(
                  icon: Icons.health_and_safety_rounded,
                  label: 'Non-Communicable',
                  onTap: () => Get.to(() => const NonCommunicablePage()),
                ),
                _buildSidebarItem(
                  icon: Icons.analytics_outlined,
                  label: 'Mortality',
                  onTap: () => Get.to(() => const MortalityPage()),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  Get.offAll(() => const Login());
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade600, Colors.red.shade700],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: Colors.white.withOpacity(0.08),
          splashColor: primaryAqua.withOpacity(0.2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      colors: [
                        primaryAqua.withOpacity(0.15),
                        primaryAqua.withOpacity(0.05),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: isActive ? primaryAqua : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? primaryAqua.withOpacity(0.15)
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    color: isActive
                        ? primaryAqua
                        : Colors.white.withOpacity(0.8),
                    size: 18,
                  ),
                ),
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
                  ),
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: primaryAqua,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    final darkDeepTeal = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final mutedCoolGray = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.coronavirus_rounded, color: primaryAqua, size: 32),
          const SizedBox(width: 16),
          Text(
            'Communicable Disease Management',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Patient',
            onPressed: () => _showAddPatientDialog(),
            color: primaryAqua,
            iconSize: 28,
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Data',
            onPressed: () {
              _loadMetrics();
              _loadPatients();
            },
            color: mutedCoolGray,
            iconSize: 28,
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
            color: mutedCoolGray,
            iconSize: 28,
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
            color: mutedCoolGray,
            iconSize: 28,
          ),
        ],
      ),
    );
  }

  // Overview Dashboard Section
  Widget _buildOverviewDashboard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    final darkDeepTeal = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: primaryAqua,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Communicable Disease Overview',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            if (_isLoadingMetrics)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              )
            else
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Active Cases',
                          value: _activeCases.toString(),
                          icon: Icons.people,
                          color: Colors.white,
                          textColor: primaryAqua,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Control Rate',
                          value: '${_controlRate.toStringAsFixed(1)}%',
                          icon: Icons.trending_up,
                          color: Colors.white,
                          textColor: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildDiseaseTypeCard(primaryAqua: primaryAqua, darkDeepTeal: darkDeepTeal),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: textColor, size: 28),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: textColor.withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseTypeCard({required Color primaryAqua, required Color darkDeepTeal}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medical_services, color: primaryAqua, size: 24),
              const SizedBox(width: 8),
              Text(
                'Disease Types',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._diseaseTypes.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.key,
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primaryAqua.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      entry.value.toString(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primaryAqua,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Search Bar
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterPatients,
        style: TextStyle(
          color: AppTheme.darkDeepTeal, // Fixed: Dark text for visibility
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Search by patient name, condition, or status...',
          hintStyle: TextStyle(color: AppTheme.mutedCoolGray),
          prefixIcon: Icon(Icons.search, color: AppTheme.primaryAqua),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: AppTheme.mutedCoolGray),
                  onPressed: () {
                    _searchController.clear();
                    _filterPatients('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // Patient Cards
  Widget _buildPatientCards() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedCoolGray = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    
    if (_filteredPatients.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: mutedCoolGray.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                _searchQuery.isEmpty
                    ? 'No patients found'
                    : 'No results for "$_searchQuery"',
                style: TextStyle(fontSize: 16, color: mutedCoolGray),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _filteredPatients.map((patient) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildPatientCard(patient),
        );
      }).toList(),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Patient Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryAqua.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.primaryAqua,
                  child: Text(
                    patient['patientName']
                        .toString()
                        .substring(0, 1)
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient['patientName'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkDeepTeal, // Fixed: Dark text
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${patient['age']} years • ${patient['gender']}',
                        style: TextStyle(fontSize: 13, color: AppTheme.mutedCoolGray),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(patient['currentStatus']),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    patient['currentStatus'],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Patient Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow(
                  icon: Icons.medical_information,
                  label: 'Condition',
                  value: patient['condition'],
                  color: AppTheme.critical,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  icon: Icons.medication,
                  label: 'Treatment',
                  value: patient['treatment'],
                  color: AppTheme.purple,
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailRow(
                        icon: Icons.calendar_today,
                        label: 'Last Visit',
                        value: _formatDate(patient['lastVisit']),
                        color: AppTheme.lightPrimary,
                        isCompact: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDetailRow(
                        icon: Icons.event,
                        label: 'Next Visit',
                        value: _formatDate(patient['nextVisit']),
                        color: AppTheme.success,
                        isCompact: true,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildVitalSign(
                        icon: Icons.favorite,
                        label: 'Blood Pressure',
                        value: patient['bloodPressure'],
                        primaryColor: AppTheme.lightPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildVitalSign(
                        icon: Icons.water_drop,
                        label: 'Blood Sugar',
                        value: patient['bloodSugar'],
                        primaryColor: AppTheme.lightPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: Icons.visibility,
                  label: 'View',
                  color: AppTheme.lightPrimary,
                  onTap: () => _viewPatientDetails(patient),
                ),
                _buildActionButton(
                  icon: Icons.edit,
                  label: 'Edit',
                  color: AppTheme.purple,
                  onTap: () => _editPatient(patient),
                ),
                _buildActionButton(
                  icon: Icons.medical_services,
                  label: 'Treatment',
                  color: AppTheme.success,
                  onTap: () => _manageTreatment(patient),
                ),
                _buildActionButton(
                  icon: Icons.history,
                  label: 'History',
                  color: AppTheme.warning,
                  onTap: () => _viewHistory(patient),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isCompact = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: isCompact ? 18 : 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isCompact ? 11 : 12,
                  color: AppTheme.mutedCoolGray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: isCompact ? 13 : 14,
                  color: AppTheme.darkDeepTeal, // Fixed: Dark text
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVitalSign({
    required IconData icon,
    required String label,
    required String value,
    required Color primaryColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: AppTheme.mutedCoolGray),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkDeepTeal, // Fixed: Dark text
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.month}/${date.day}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  // Action Methods
  void _showAddPatientDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    
    Get.snackbar(
      'Add Patient',
      'Patient registration form coming soon',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: primaryAqua,
      colorText: Colors.white,
    );
  }

  void _viewPatientDetails(Map<String, dynamic> patient) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkDeepTeal = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final mutedCoolGray = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final primaryAqua = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          patient['patientName'],
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoItem('Patient ID', patient['id']),
              _buildInfoItem('Age', '${patient['age']} years'),
              _buildInfoItem('Gender', patient['gender']),
              _buildInfoItem('Condition', patient['condition']),
              _buildInfoItem('Status', patient['currentStatus']),
              _buildInfoItem('Treatment', patient['treatment']),
              _buildInfoItem('Blood Pressure', patient['bloodPressure']),
              _buildInfoItem('Blood Sugar', patient['bloodSugar']),
              _buildInfoItem('Last Visit', patient['lastVisit']),
              _buildInfoItem('Next Visit', patient['nextVisit']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: primaryAqua)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkDeepTeal = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final mutedCoolGray = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: mutedCoolGray,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _editPatient(Map<String, dynamic> patient) {
    Get.snackbar(
      'Edit Patient',
      'Editing ${patient['patientName']}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.purple,
      colorText: Colors.white,
    );
  }

  void _manageTreatment(Map<String, dynamic> patient) {
    Get.snackbar(
      'Manage Treatment',
      'Treatment plan for ${patient['patientName']}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.success,
      colorText: Colors.white,
    );
  }

  void _viewHistory(Map<String, dynamic> patient) {
    Get.snackbar(
      'Medical History',
      'Viewing history for ${patient['patientName']}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.warning,
      colorText: Colors.white,
    );
  }
}
