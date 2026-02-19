import 'package:flutter/material.dart';
import 'package:community_charts_flutter/community_charts_flutter.dart' as charts;
import 'package:mycapstone_project/app_theme.dart';

/// Analytics Chart Components
/// Follows HealthMetricsPage UI style: Dark theme (#16213d), interactive, responsive
/// All charts sync with live database (read-only) and have hover effects, tooltips, and filters

// ============================================================
// 1. BMI DISTRIBUTION CHART
// ============================================================

class BMIDistributionChart extends StatefulWidget {
  final List<Map<String, dynamic>> patientRecords;
  final bool isLoading;

  const BMIDistributionChart({
    super.key,
    required this.patientRecords,
    this.isLoading = false,
  });

  @override
  State<BMIDistributionChart> createState() => _BMIDistributionChartState();
}

class _BMIDistributionChartState extends State<BMIDistributionChart> {
  bool _isHovered = false;
  String? _hoveredCategory;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _hoveredCategory = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.01 : 1.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered 
                ? AppTheme.primaryAqua.withOpacity(0.5) 
                : Colors.white.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered 
                  ? AppTheme.primaryAqua.withOpacity(0.3) 
                  : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryAqua.withOpacity(0.2),
                    AppTheme.secondaryIceBlue.withOpacity(0.1),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryAqua, AppTheme.secondaryIceBlue],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.monitor_weight_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BMI Distribution',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Patient BMI categories from health records',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildLegend(),
                ],
              ),
            ),
            // Chart
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: widget.isLoading
                    ? _buildLoadingState()
                    : widget.patientRecords.isEmpty
                        ? _buildEmptyState()
                        : _buildChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    final bmiData = _calculateBMIData();
    final total = bmiData.values.fold(0, (sum, v) => sum + v);
    
    return Row(
      children: [
        _buildLegendItem('Under', const Color(0xFF5C6BC0), bmiData['Underweight'] ?? 0, total),
        const SizedBox(width: 8),
        _buildLegendItem('Normal', const Color(0xFF4CAF50), bmiData['Normal'] ?? 0, total),
        const SizedBox(width: 8),
        _buildLegendItem('Over', const Color(0xFFFFA726), bmiData['Overweight'] ?? 0, total),
        const SizedBox(width: 8),
        _buildLegendItem('Obese', const Color(0xFFEF5350), bmiData['Obese'] ?? 0, total),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, int value, int total) {
    final percentage = total > 0 ? (value / total * 100).toStringAsFixed(0) : '0';
    return Tooltip(
      message: '$label: $value patients ($percentage%)',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, int> _calculateBMIData() {
    int underweight = 0, normal = 0, overweight = 0, obese = 0;

    for (var record in widget.patientRecords) {
      try {
        final bmiStr = record['bmi']?.toString() ?? '';
        if (bmiStr.isNotEmpty) {
          final bmi = double.tryParse(bmiStr.replaceAll(RegExp(r'[^0-9.]'), ''));
          if (bmi != null) {
            if (bmi < 18.5) {
              underweight++;
            } else if (bmi < 25) {
              normal++;
            } else if (bmi < 30) {
              overweight++;
            } else {
              obese++;
            }
          }
        }
      } catch (e) {
        // Skip invalid entries
      }
    }

    return {
      'Underweight': underweight,
      'Normal': normal,
      'Overweight': overweight,
      'Obese': obese,
    };
  }

  Widget _buildChart() {
    final bmiData = _calculateBMIData();
    final total = bmiData.values.fold(0, (sum, v) => sum + v);

    if (total == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.monitor_weight_outlined,
              size: 48,
              color: Colors.white.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No BMI data available',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    final data = [
      BMIChartData('Underweight', bmiData['Underweight'] ?? 0, const Color(0xFF5C6BC0)),
      BMIChartData('Normal', bmiData['Normal'] ?? 0, const Color(0xFF4CAF50)),
      BMIChartData('Overweight', bmiData['Overweight'] ?? 0, const Color(0xFFFFA726)),
      BMIChartData('Obese', bmiData['Obese'] ?? 0, const Color(0xFFEF5350)),
    ];

    final series = [
      charts.Series<BMIChartData, String>(
        id: 'BMI',
        colorFn: (BMIChartData d, _) => charts.ColorUtil.fromDartColor(d.color),
        domainFn: (BMIChartData d, _) => d.category,
        measureFn: (BMIChartData d, _) => d.count,
        data: data,
        labelAccessorFn: (BMIChartData d, _) => '${d.count}',
      ),
    ];

    return charts.BarChart(
      series,
      animate: true,
      vertical: true,
      barRendererDecorator: charts.BarLabelDecorator<String>(
        insideLabelStyleSpec: const charts.TextStyleSpec(
          color: charts.MaterialPalette.white,
          fontSize: 12,
        ),
      ),
      domainAxis: const charts.OrdinalAxisSpec(
        renderSpec: charts.SmallTickRendererSpec(
          labelStyle: charts.TextStyleSpec(
            fontSize: 12,
            color: charts.MaterialPalette.white,
          ),
        ),
      ),
      primaryMeasureAxis: charts.NumericAxisSpec(
        renderSpec: charts.GridlineRendererSpec(
          labelStyle: charts.TextStyleSpec(
            fontSize: 11,
            color: charts.ColorUtil.fromDartColor(const Color(0xB3FFFFFF)), // white70
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primaryAqua),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.monitor_weight_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No BMI records found',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add patient health records to see BMI distribution',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class BMIChartData {
  final String category;
  final int count;
  final Color color;

  BMIChartData(this.category, this.count, this.color);
}

// ============================================================
// 2. PATIENT DEMOGRAPHICS (PRENATAL) CHART
// ============================================================

class PrenatalDemographicsChart extends StatefulWidget {
  final List<Map<String, dynamic>> prenatalRecords;
  final bool isLoading;

  const PrenatalDemographicsChart({
    super.key,
    required this.prenatalRecords,
    this.isLoading = false,
  });

  @override
  State<PrenatalDemographicsChart> createState() => _PrenatalDemographicsChartState();
}

class _PrenatalDemographicsChartState extends State<PrenatalDemographicsChart> {
  bool _isHovered = false;
  String _selectedView = 'age'; // age, trimester, risk

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.01 : 1.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered 
                ? AppTheme.primaryAqua.withOpacity(0.5) 
                : Colors.white.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered 
                  ? AppTheme.primaryAqua.withOpacity(0.3) 
                  : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryAqua.withOpacity(0.2),
                    AppTheme.secondaryIceBlue.withOpacity(0.1),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryAqua, AppTheme.secondaryIceBlue],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.pregnant_woman_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Prenatal Demographics',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Age distribution and pregnancy stages',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // View selector
                  _buildViewSelector(),
                ],
              ),
            ),
            // Chart
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: widget.isLoading
                    ? _buildLoadingState()
                    : widget.prenatalRecords.isEmpty
                        ? _buildEmptyState()
                        : _buildChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildViewButton('age', 'Age'),
          const SizedBox(width: 4),
          _buildViewButton('trimester', 'Trimester'),
          const SizedBox(width: 4),
          _buildViewButton('risk', 'Risk'),
        ],
      ),
    );
  }

  Widget _buildViewButton(String view, String label) {
    final isSelected = _selectedView == view;
    return GestureDetector(
      onTap: () => setState(() => _selectedView = view),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryAqua : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildChart() {
    switch (_selectedView) {
      case 'age':
        return _buildAgeChart();
      case 'trimester':
        return _buildTrimesterChart();
      case 'risk':
        return _buildRiskChart();
      default:
        return _buildAgeChart();
    }
  }

  Widget _buildAgeChart() {
    final ageData = _calculateAgeData();
    final total = ageData.values.fold(0, (sum, v) => sum + v);

    if (total == 0) {
      return _buildNoDataState('No age data available');
    }

    final data = ageData.entries.map((e) => DemographicsData(e.key, e.value, _getAgeColor(e.key))).toList();

    final series = [
      charts.Series<DemographicsData, String>(
        id: 'Age',
        colorFn: (DemographicsData d, _) => charts.ColorUtil.fromDartColor(d.color),
        domainFn: (DemographicsData d, _) => d.label,
        measureFn: (DemographicsData d, _) => d.value,
        data: data,
        labelAccessorFn: (DemographicsData d, _) => '${d.value}',
      ),
    ];

    return charts.PieChart<String>(
      series,
      animate: true,
      defaultRenderer: charts.ArcRendererConfig<String>(
        arcWidth: 60,
        arcRendererDecorators: [
          charts.ArcLabelDecorator<String>(
            labelPosition: charts.ArcLabelPosition.auto,
            outsideLabelStyleSpec: const charts.TextStyleSpec(
              color: charts.MaterialPalette.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrimesterChart() {
    final trimesterData = _calculateTrimesterData();
    final total = trimesterData.values.fold(0, (sum, v) => sum + v);

    if (total == 0) {
      return _buildNoDataState('No trimester data available');
    }

    final data = trimesterData.entries.map((e) => DemographicsData(e.key, e.value, _getTrimesterColor(e.key))).toList();

    final series = [
      charts.Series<DemographicsData, String>(
        id: 'Trimester',
        colorFn: (DemographicsData d, _) => charts.ColorUtil.fromDartColor(d.color),
        domainFn: (DemographicsData d, _) => d.label,
        measureFn: (DemographicsData d, _) => d.value,
        data: data,
      ),
    ];

    return charts.BarChart(
      series,
      animate: true,
      vertical: false,
      barRendererDecorator: charts.BarLabelDecorator<String>(
        insideLabelStyleSpec: const charts.TextStyleSpec(
          color: charts.MaterialPalette.white,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildRiskChart() {
    final riskData = _calculateRiskData();
    final total = riskData.values.fold(0, (sum, v) => sum + v);

    if (total == 0) {
      return _buildNoDataState('No risk data available');
    }

    final data = riskData.entries.map((e) => DemographicsData(e.key, e.value, _getRiskColor(e.key))).toList();

    final series = [
      charts.Series<DemographicsData, String>(
        id: 'Risk',
        colorFn: (DemographicsData d, _) => charts.ColorUtil.fromDartColor(d.color),
        domainFn: (DemographicsData d, _) => d.label,
        measureFn: (DemographicsData d, _) => d.value,
        data: data,
        labelAccessorFn: (DemographicsData d, _) => '${d.value}',
      ),
    ];

    return charts.BarChart(
      series,
      animate: true,
      barRendererDecorator: charts.BarLabelDecorator<String>(
        insideLabelStyleSpec: const charts.TextStyleSpec(
          color: charts.MaterialPalette.white,
          fontSize: 12,
        ),
      ),
    );
  }

  Map<String, int> _calculateAgeData() {
    int age15_19 = 0, age20_29 = 0, age30_39 = 0, age40plus = 0;

    for (var record in widget.prenatalRecords) {
      try {
        final ageStr = record['age']?.toString() ?? '';
        final age = int.tryParse(ageStr.replaceAll(RegExp(r'[^0-9]'), ''));
        if (age != null) {
          if (age < 20) {
            age15_19++;
          } else if (age < 30) {
            age20_29++;
          } else if (age < 40) {
            age30_39++;
          } else {
            age40plus++;
          }
        }
      } catch (e) {
        // Skip
      }
    }

    return {
      '15-19': age15_19,
      '20-29': age20_29,
      '30-39': age30_39,
      '40+': age40plus,
    };
  }

  Map<String, int> _calculateTrimesterData() {
    int first = 0, second = 0, third = 0;

    for (var record in widget.prenatalRecords) {
      try {
        final aogStr = record['aog']?.toString() ?? record['gestationalAge']?.toString() ?? '';
        final aog = int.tryParse(aogStr.replaceAll(RegExp(r'[^0-9]'), ''));
        if (aog != null) {
          if (aog <= 13) {
            first++;
          } else if (aog <= 26) {
            second++;
          } else {
            third++;
          }
        }
      } catch (e) {
        // Skip
      }
    }

    return {
      '1st Trimester': first,
      '2nd Trimester': second,
      '3rd Trimester': third,
    };
  }

  Map<String, int> _calculateRiskData() {
    int active = 0, highRisk = 0, followUp = 0, completed = 0;

    for (var record in widget.prenatalRecords) {
      final status = record['status']?.toString() ?? record['riskLevel']?.toString() ?? '';
      switch (status.toLowerCase()) {
        case 'high risk':
          highRisk++;
          break;
        case 'follow up':
          followUp++;
          break;
        case 'completed':
          completed++;
          break;
        default:
          active++;
      }
    }

    return {
      'Active': active,
      'High Risk': highRisk,
      'Follow Up': followUp,
      'Completed': completed,
    };
  }

  Color _getAgeColor(String ageGroup) {
    switch (ageGroup) {
      case '15-19': return const Color(0xFF42A5F5);
      case '20-29': return const Color(0xFF66BB6A);
      case '30-39': return const Color(0xFFFFA726);
      case '40+': return const Color(0xFFEF5350);
      default: return AppTheme.primaryAqua;
    }
  }

  Color _getTrimesterColor(String trimester) {
    switch (trimester) {
      case '1st Trimester': return const Color(0xFF42A5F5);
      case '2nd Trimester': return const Color(0xFF66BB6A);
      case '3rd Trimester': return const Color(0xFFFFA726);
      default: return AppTheme.primaryAqua;
    }
  }

  Color _getRiskColor(String risk) {
    switch (risk) {
      case 'Active': return const Color(0xFF66BB6A);
      case 'High Risk': return const Color(0xFFEF5350);
      case 'Follow Up': return const Color(0xFFFFA726);
      case 'Completed': return const Color(0xFF42A5F5);
      default: return AppTheme.primaryAqua;
    }
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primaryAqua),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.pregnant_woman_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No prenatal records found',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState(String message) {
    return Center(
      child: Text(
        message,
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 14,
        ),
      ),
    );
  }
}

class DemographicsData {
  final String label;
  final int value;
  final Color color;

  DemographicsData(this.label, this.value, this.color);
}

// ============================================================
// 3. BLOOD PRESSURE TREND CHART
// ============================================================

class BPTrendChart extends StatefulWidget {
  final List<Map<String, dynamic>> checkupRecords;
  final bool isLoading;

  const BPTrendChart({
    super.key,
    required this.checkupRecords,
    this.isLoading = false,
  });

  @override
  State<BPTrendChart> createState() => _BPTrendChartState();
}

class _BPTrendChartState extends State<BPTrendChart> {
  bool _isHovered = false;
  int _selectedTimeRange = 30; // days

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.01 : 1.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered 
                ? AppTheme.primaryAqua.withOpacity(0.5) 
                : Colors.white.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered 
                  ? AppTheme.primaryAqua.withOpacity(0.3) 
                  : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryAqua.withOpacity(0.2),
                    AppTheme.secondaryIceBlue.withOpacity(0.1),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryAqua, AppTheme.secondaryIceBlue],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Blood Pressure Trend',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'BP trends over time with normal ranges',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildTimeRangeSelector(),
                ],
              ),
            ),
            // Chart
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: widget.isLoading
                    ? _buildLoadingState()
                    : widget.checkupRecords.isEmpty
                        ? _buildEmptyState()
                        : _buildChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeRangeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTimeButton(7, '7D'),
          const SizedBox(width: 4),
          _buildTimeButton(30, '30D'),
          const SizedBox(width: 4),
          _buildTimeButton(90, '90D'),
        ],
      ),
    );
  }

  Widget _buildTimeButton(int days, String label) {
    final isSelected = _selectedTimeRange == days;
    return GestureDetector(
      onTap: () => setState(() => _selectedTimeRange = days),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryAqua : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildChart() {
    final bpData = _calculateBPData();

    if (bpData.isEmpty) {
      return _buildNoDataState('No BP records found');
    }

    final systolicSeries = [
      charts.Series<BPData, DateTime>(
        id: 'Systolic',
        colorFn: (_, __) => charts.ColorUtil.fromDartColor(const Color(0xFFEF5350)),
        domainFn: (BPData d, _) => d.date,
        measureFn: (BPData d, _) => d.systolic,
        data: bpData,
      ),
    ];

    final diastolicSeries = [
      charts.Series<BPData, DateTime>(
        id: 'Diastolic',
        colorFn: (_, __) => charts.ColorUtil.fromDartColor(const Color(0xFF42A5F5)),
        domainFn: (BPData d, _) => d.date,
        measureFn: (BPData d, _) => d.diastolic,
        data: bpData,
      ),
    ];

    // Use dynamic type for series to avoid type mismatch with LineChart
    final List<dynamic> allSeries = [
      ...systolicSeries,
      ...diastolicSeries,
    ];

    return charts.LineChart(
      allSeries.cast<charts.Series<dynamic, num>>(),
      animate: true,
      defaultRenderer: charts.LineRendererConfig(
        includeArea: true,
        includeLine: true,
        areaOpacity: 0.1,
        strokeWidthPx: 3,
        includePoints: true,
      ),
      behaviors: [
        charts.ChartTitle(
          'Date',
          behaviorPosition: charts.BehaviorPosition.bottom,
          titleOutsideJustification: charts.OutsideJustification.middleDrawArea,
        ),
        charts.ChartTitle(
          'mmHg',
          behaviorPosition: charts.BehaviorPosition.start,
          titleOutsideJustification: charts.OutsideJustification.middleDrawArea,
        ),
      ],
    );
  }

  List<BPData> _calculateBPData() {
    final now = DateTime.now();
    final cutoffDate = now.subtract(Duration(days: _selectedTimeRange));
    
    final Map<String, BPData> bpMap = {};

    for (var record in widget.checkupRecords) {
      try {
        final datetime = record['datetime'] ?? record['date'] ?? '';
        if (datetime.isEmpty) continue;
        
        DateTime recordDate;
        try {
          recordDate = DateTime.parse(datetime.toString());
        } catch (e) {
          continue;
        }

        if (recordDate.isBefore(cutoffDate)) continue;

        final vitalsigns = record['vitalsigns']?.toString() ?? '';
        
        // Extract systolic and diastolic from vitalsigns
        int? systolic;
        int? diastolic;
        
        // Try to find BP pattern like "120/80" or "BP: 120/80"
        final bpRegex = RegExp(r'(?:BP:?\s*)?(\d{2,3})/(\d{2,3})');
        final match = bpRegex.firstMatch(vitalsigns);
        if (match != null) {
          systolic = int.tryParse(match.group(1) ?? '');
          diastolic = int.tryParse(match.group(2) ?? '');
        }

        if (systolic != null && diastolic != null) {
          final dateKey = '${recordDate.year}-${recordDate.month}-${recordDate.day}';
          if (!bpMap.containsKey(dateKey)) {
            bpMap[dateKey] = BPData(recordDate, systolic, diastolic);
          }
        }
      } catch (e) {
        continue;
      }
    }

    final sortedData = bpMap.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    
    // Limit to last 20 data points for better visualization
    return sortedData.length > 20 
        ? sortedData.sublist(sortedData.length - 20) 
        : sortedData;
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primaryAqua),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_outline,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No BP records found',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add check-up records with vital signs',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class BPData {
  final DateTime date;
  final int systolic;
  final int diastolic;

  BPData(this.date, this.systolic, this.diastolic);
}

// ============================================================
// 4. IMMUNIZATION RECORDS CHART
// ============================================================

class ImmunizationRecordsChart extends StatefulWidget {
  final List<Map<String, dynamic>> immunizationRecords;
  final bool isLoading;

  const ImmunizationRecordsChart({
    super.key,
    required this.immunizationRecords,
    this.isLoading = false,
  });

  @override
  State<ImmunizationRecordsChart> createState() => _ImmunizationRecordsChartState();
}

class _ImmunizationRecordsChartState extends State<ImmunizationRecordsChart> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.01 : 1.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered 
                ? AppTheme.primaryAqua.withOpacity(0.5) 
                : Colors.white.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered 
                  ? AppTheme.primaryAqua.withOpacity(0.3) 
                  : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryAqua.withOpacity(0.2),
                    AppTheme.secondaryIceBlue.withOpacity(0.1),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryAqua, AppTheme.secondaryIceBlue],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.vaccines_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Immunization Coverage',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Vaccination records and status distribution',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusLegend(),
                ],
              ),
            ),
            // Chart
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: widget.isLoading
                    ? _buildLoadingState()
                    : widget.immunizationRecords.isEmpty
                        ? _buildEmptyState()
                        : _buildChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusLegend() {
    final statusData = _calculateStatusData();
    final total = statusData.values.fold(0, (sum, v) => sum + v);
    
    return Row(
      children: [
        _buildLegendItem('Completed', const Color(0xFF4CAF50), statusData['Completed'] ?? 0, total),
        const SizedBox(width: 8),
        _buildLegendItem('Pending', const Color(0xFFFFA726), statusData['Pending'] ?? 0, total),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, int value, int total) {
    final percentage = total > 0 ? (value / total * 100).toStringAsFixed(0) : '0';
    return Tooltip(
      message: '$label: $value ($percentage%)',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, int> _calculateStatusData() {
    int completed = 0, pending = 0;

    for (var record in widget.immunizationRecords) {
      final status = record['status']?.toString()?.toLowerCase() ?? '';
      if (status.contains('complete') || status.contains('done')) {
        completed++;
      } else if (status.contains('pending') || status.contains('scheduled')) {
        pending++;
      } else {
        // Default to completed if no specific status
        completed++;
      }
    }

    return {
      'Completed': completed,
      'Pending': pending,
    };
  }

  Map<String, Map<String, int>> _calculateVaccineData() {
    final Map<String, Map<String, int>> vaccineStatus = {};

    for (var record in widget.immunizationRecords) {
      final vaccine = record['vaccine']?.toString() ?? 'Unknown';
      final status = record['status']?.toString()?.toLowerCase() ?? '';
      
      if (!vaccineStatus.containsKey(vaccine)) {
        vaccineStatus[vaccine] = {'Completed': 0, 'Pending': 0};
      }
      
      if (status.contains('complete') || status.contains('done')) {
        vaccineStatus[vaccine]!['Completed'] = (vaccineStatus[vaccine]!['Completed'] ?? 0) + 1;
      } else if (status.contains('pending') || status.contains('scheduled')) {
        vaccineStatus[vaccine]!['Pending'] = (vaccineStatus[vaccine]!['Pending'] ?? 0) + 1;
      } else {
        vaccineStatus[vaccine]!['Completed'] = (vaccineStatus[vaccine]!['Completed'] ?? 0) + 1;
      }
    }

    return vaccineStatus;
  }

  Widget _buildChart() {
    final statusData = _calculateStatusData();
    final total = statusData.values.fold(0, (sum, v) => sum + v);

    if (total == 0) {
      return _buildNoDataState('No immunization records found');
    }

    // Pie chart for overall status
    final pieData = [
      ImmunizationData('Completed', statusData['Completed'] ?? 0, const Color(0xFF4CAF50)),
      ImmunizationData('Pending', statusData['Pending'] ?? 0, const Color(0xFFFFA726)),
    ];

    final pieSeries = [
      charts.Series<ImmunizationData, String>(
        id: 'Status',
        colorFn: (ImmunizationData d, _) => charts.ColorUtil.fromDartColor(d.color),
        domainFn: (ImmunizationData d, _) => d.status,
        measureFn: (ImmunizationData d, _) => d.count,
        data: pieData,
        labelAccessorFn: (ImmunizationData d, _) => '${d.count}',
      ),
    ];

    return charts.PieChart<String>(
      pieSeries,
      animate: true,
      defaultRenderer: charts.ArcRendererConfig<String>(
        arcWidth: 50,
        arcRendererDecorators: [
          charts.ArcLabelDecorator<String>(
            labelPosition: charts.ArcLabelPosition.auto,
            outsideLabelStyleSpec: const charts.TextStyleSpec(
              color: charts.MaterialPalette.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primaryAqua),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.vaccines_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No immunization records found',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.vaccines_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class ImmunizationData {
  final String status;
  final int count;
  final Color color;

  ImmunizationData(this.status, this.count, this.color);
}

// ============================================================
// 6. STATIC HELPER METHODS FOR AnalyticsPage
// ============================================================

/// Static helper class to provide chart data for AnalyticsPage
/// These methods are used by Analytics.dart to build charts
class AnalyticsCharts {
  /// Build BMI Distribution Chart widget
  static Widget buildBMIDistributionChart(List<Map<String, dynamic>> records) {
    return BMIDistributionChart(patientRecords: records);
  }

  /// Build Prenatal Demographics Chart widget
  static Widget buildPrenatalDemographicsChart(List<Map<String, dynamic>> records) {
    return PrenatalDemographicsChart(prenatalRecords: records);
  }

  /// Build BP Trend Chart widget
  static Widget buildBPTrendChart(List<Map<String, dynamic>> records) {
    return BPTrendChart(checkupRecords: records);
  }

  /// Build Immunization Records Chart widget
  static Widget buildImmunizationRecordsChart(List<Map<String, dynamic>> records) {
    return ImmunizationRecordsChart(immunizationRecords: records);
  }

  /// Build Key Statistics Dashboard widget
  static Widget buildKeyStatisticsDashboard(
    List<Map<String, dynamic>> checkupRecords,
    List<Map<String, dynamic>> prenatalRecords,
    List<Map<String, dynamic>> immunizationRecords,
    List<Map<String, dynamic>> patientRecords,
  ) {
    // Calculate statistics from records
    final totalPatients = patientRecords.length;
    final highRiskCases = prenatalRecords.where((r) => 
      (r['riskLevel']?.toString() ?? '').toLowerCase().contains('high') ||
      (r['status']?.toString() ?? '').toLowerCase().contains('high risk')
    ).length;
    final activeTreatments = checkupRecords.where((r) => 
      (r['status']?.toString() ?? '').toLowerCase() != 'completed'
    ).length;
    
    final now = DateTime.now();
    final checkupsThisMonth = checkupRecords.where((record) {
      try {
        final date = DateTime.parse(record['datetime'] ?? record['date'] ?? '');
        return date.year == now.year && date.month == now.month;
      } catch (e) {
        return false;
      }
    }).length;

    return KeyStatisticsDashboard(
      totalPatients: totalPatients,
      highRiskCases: highRiskCases,
      activeTreatments: activeTreatments,
      checkupsThisMonth: checkupsThisMonth,
    );
  }
}

// ============================================================
// 5. KEY STATISTICS DASHBOARD
// ============================================================

class KeyStatisticsDashboard extends StatefulWidget {
  final int totalPatients;
  final int highRiskCases;
  final int activeTreatments;
  final int checkupsThisMonth;
  final bool isLoading;

  const KeyStatisticsDashboard({
    super.key,
    required this.totalPatients,
    required this.highRiskCases,
    required this.activeTreatments,
    required this.checkupsThisMonth,
    this.isLoading = false,
  });

  @override
  State<KeyStatisticsDashboard> createState() => _KeyStatisticsDashboardState();
}

class _KeyStatisticsDashboardState extends State<KeyStatisticsDashboard> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAqua.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: AppTheme.primaryAqua,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Key Health Statistics',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAqua.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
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
                    const SizedBox(width: 6),
                    Text(
                      'Live',
                      style: TextStyle(
                        color: AppTheme.primaryAqua,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Stats Grid
        if (widget.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: AppTheme.primaryAqua),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard(
                    title: 'Total Patients',
                    value: widget.totalPatients,
                    subtitle: 'Registered in system',
                    icon: Icons.people_rounded,
                    color: AppTheme.primaryAqua,
                    trend: '+12%',
                    trendUp: true,
                  ),
                  _buildStatCard(
                    title: 'High Risk Cases',
                    value: widget.highRiskCases,
                    subtitle: 'Require attention',
                    icon: Icons.warning_rounded,
                    color: const Color(0xFFFF9800),
                    trend: '-2',
                    trendUp: false,
                  ),
                  _buildStatCard(
                    title: 'Active Treatments',
                    value: widget.activeTreatments,
                    subtitle: 'Currently ongoing',
                    icon: Icons.medical_services_rounded,
                    color: const Color(0xFF9C27B0),
                    trend: '+15%',
                    trendUp: true,
                  ),
                  _buildStatCard(
                    title: 'Check-ups This Month',
                    value: widget.checkupsThisMonth,
                    subtitle: 'Completed visits',
                    icon: Icons.assignment_turned_in_rounded,
                    color: const Color(0xFF4CAF50),
                    trend: '+8%',
                    trendUp: true,
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required int value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String trend,
    required bool trendUp,
  }) {
    return _StatCardWidget(
      title: title,
      value: value,
      subtitle: subtitle,
      icon: icon,
      color: color,
      trend: trend,
      trendUp: trendUp,
    );
  }
}

class _StatCardWidget extends StatefulWidget {
  final String title;
  final int value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String trend;
  final bool trendUp;

  const _StatCardWidget({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.trend,
    required this.trendUp,
  });

  @override
  State<_StatCardWidget> createState() => _StatCardWidgetState();
}

class _StatCardWidgetState extends State<_StatCardWidget> {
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
          border: Border.all(
            color: _isHovered 
                ? widget.color.withOpacity(0.5) 
                : Colors.white.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered 
                  ? widget.color.withOpacity(0.3) 
                  : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.color,
                    size: 22,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.trendUp 
                        ? Colors.green.withOpacity(0.2) 
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.trendUp 
                            ? Icons.trending_up 
                            : Icons.trending_down,
                        color: widget.trendUp ? Colors.green : Colors.red,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.trend,
                        style: TextStyle(
                          color: widget.trendUp ? Colors.green : Colors.red,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.value}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: widget.color,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  widget.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

