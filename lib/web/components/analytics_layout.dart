import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';
import 'package:mycapstone_project/web/components/kpi_card.dart';

/// Power BI Style Analytics Layout
/// Features: KPI row, Chart grid, Geography card with Philippines map
class AnalyticsLayout extends StatelessWidget {
  // KPIs
  final List<AnalyticsKPI> kpis;
  
  // Chart widgets
  final List<Widget> charts;
  
  // Geography map widget
  final Widget? geographyCard;
  
  // Loading state
  final bool isLoading;
  
  // Refresh callback
  final VoidCallback? onRefresh;

  const AnalyticsLayout({
    super.key,
    required this.kpis,
    required this.charts,
    this.geographyCard,
    this.isLoading = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final backgroundColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with refresh
          _buildHeader(context, primaryColor),
          const SizedBox(height: AppTheme.spacingL),
          
          // KPI Row
          _buildKPIRow(context),
          const SizedBox(height: AppTheme.spacingXL),
          
          // Charts Grid
          _buildChartsGrid(context),
          
          // Geography Card
          if (geographyCard != null) ...[
            const SizedBox(height: AppTheme.spacingXL),
            geographyCard!,
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color primaryColor) {
    return Row(
      children: [
        Icon(
          Icons.analytics_rounded,
          color: primaryColor,
          size: 32,
        ),
        const SizedBox(width: AppTheme.spacingM),
        Text(
          'Analytics Overview',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        if (onRefresh != null)
          ElevatedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
      ],
    );
  }

  Widget _buildKPIRow(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kpis.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppTheme.spacingM),
        itemBuilder: (context, index) {
          final kpi = kpis[index];
          return SizedBox(
            width: 240,
            child: KpiCard(
              title: kpi.title,
              value: kpi.value,
              subtitle: kpi.subtitle,
              icon: kpi.icon,
              color: kpi.color,
              trend: kpi.trend,
              isLoading: isLoading,
              onTap: kpi.onTap,
            ),
          );
        },
      ),
    );
  }

  Widget _buildChartsGrid(BuildContext context) {
    if (charts.isEmpty) {
      return const SizedBox.shrink();
    }
    
    // If 2 charts, show side by side
    if (charts.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: charts[0]),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(child: charts[1]),
        ],
      );
    }
    
    // If more than 2, show in grid of 2
    final rows = <Widget>[];
    for (var i = 0; i < charts.length; i += 2) {
      if (i + 1 < charts.length) {
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: charts[i]),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(child: charts[i + 1]),
            ],
          ),
        );
      } else {
        rows.add(charts[i]);
      }
      if (i + 2 < charts.length) {
        rows.add(const SizedBox(height: AppTheme.spacingM));
      }
    }
    
    return Column(children: rows);
  }
}

/// Analytics KPI data model
class AnalyticsKPI {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final String? trend;
  final VoidCallback? onTap;

  const AnalyticsKPI({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trend,
    this.onTap,
  });
}

/// Geography Card with Philippines Map
/// Highlights Malaybalay City and Barangay 3
class GeographyCard extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onRefresh;

  const GeographyCard({
    super.key,
    this.isLoading = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCardBackground : AppTheme.lightCardBackground;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Icon(
                  Icons.map_rounded,
                  color: primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Geographic Distribution',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Patient locations across Malaybalay City',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedCoolGray,
                      ),
                    ),
                  ],
                ),
              ),
              if (onRefresh != null)
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: onRefresh,
                  color: AppTheme.mutedCoolGray,
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingL),
          
          // Map Visualization
          _buildMapVisualization(context, isDark),
          
          const SizedBox(height: AppTheme.spacingL),
          
          // Location Stats
          _buildLocationStats(context, isDark),
        ],
      ),
    );
  }

  Widget _buildMapVisualization(BuildContext context, bool isDark) {
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    final secondaryColor = isDark ? AppTheme.darkSecondary : AppTheme.lightSecondary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Stack(
        children: [
          // Philippines Map SVG representation
          Center(
            child: CustomPaint(
              size: const Size(280, 200),
              painter: PhilippinesMapPainter(
                highlightColor: primaryColor,
                normalColor: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                selectedColor: secondaryColor,
              ),
            ),
          ),
          
          // Malaybalay City Marker
          Positioned(
            left: 130,
            top: 85,
            child: _buildLocationMarker(
              context,
              'Malaybalay City',
              'Province of Bukidnon',
              primaryColor,
            ),
          ),
          
          // Barangay 3 Marker
          Positioned(
            left: 125,
            top: 95,
            child: _buildPulsingMarker(context, primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationMarker(
    BuildContext context,
    String title,
    String subtitle,
    Color color,
  ) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title - $subtitle'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.location_on,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulsingMarker(BuildContext context, Color color) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.2),
      duration: const Duration(milliseconds: 1000),
      builder: (context, value, child) {
        return Container(
          width: 12 * value,
          height: 12 * value,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
            ),
          ),
        );
      },
      onEnd: () {},
    );
  }

  Widget _buildLocationStats(BuildContext context, bool isDark) {
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final cardBg = isDark ? AppTheme.darkSurface : Colors.grey.shade50;

    return Row(
      children: [
        // Malaybalay City Stats
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(color: primaryColor.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_city, color: primaryColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Malaybalay City',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Provincial Capital',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedCoolGray,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bukidnon, Region X',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedCoolGray,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spacingM),
        // Barangay 3 Stats
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(color: primaryColor.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.place, color: primaryColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Barangay 3',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Poblacion Area',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedCoolGray,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'High patient density',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.mutedCoolGray,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom painter for simplified Philippines map
class PhilippinesMapPainter extends CustomPainter {
  final Color highlightColor;
  final Color normalColor;
  final Color selectedColor;

  PhilippinesMapPainter({
    required this.highlightColor,
    required this.normalColor,
    required this.selectedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 1;

    // Draw simplified Philippines map shape
    // This is a simplified representation
    final path = Path();
    
    // Main Luzon island
    path.moveTo(size.width * 0.15, size.height * 0.2);
    path.lineTo(size.width * 0.25, size.height * 0.15);
    path.lineTo(size.width * 0.35, size.height * 0.2);
    path.lineTo(size.width * 0.38, size.height * 0.35);
    path.lineTo(size.width * 0.32, size.height * 0.45);
    path.lineTo(size.width * 0.25, size.height * 0.5);
    path.lineTo(size.width * 0.15, size.height * 0.45);
    path.lineTo(size.width * 0.1, size.height * 0.3);
    path.close();
    
    paint.color = normalColor;
    canvas.drawPath(path, paint);
    
    // Visayas islands
    final visayasPath = Path();
    visayasPath.moveTo(size.width * 0.45, size.height * 0.45);
    visayasPath.lineTo(size.width * 0.55, size.height * 0.4);
    visayasPath.lineTo(size.width * 0.58, size.height * 0.55);
    visayasPath.lineTo(size.width * 0.52, size.height * 0.65);
    visayasPath.lineTo(size.width * 0.45, size.height * 0.6);
    visayasPath.close();
    
    paint.color = normalColor;
    canvas.drawPath(visayasPath, paint);
    
    // Mindanao island (larger)
    final mindanaoPath = Path();
    mindanaoPath.moveTo(size.width * 0.45, size.height * 0.65);
    mindanaoPath.lineTo(size.width * 0.55, size.height * 0.6);
    mindanaoPath.lineTo(size.width * 0.7, size.height * 0.55);
    mindanaoPath.lineTo(size.width * 0.8, size.height * 0.65);
    mindanaoPath.lineTo(size.width * 0.85, size.height * 0.8);
    mindanaoPath.lineTo(size.width * 0.75, size.height * 0.9);
    mindanaoPath.lineTo(size.width * 0.6, size.height * 0.95);
    mindanaoPath.lineTo(size.width * 0.5, size.height * 0.85);
    mindanaoPath.lineTo(size.width * 0.42, size.height * 0.72);
    mindanaoPath.close();
    
    // Highlight Mindanao (where Malaybalay is)
    paint.color = highlightColor;
    canvas.drawPath(mindanaoPath, paint);
    
    // Draw outline
    paint
      ..style = PaintingStyle.stroke
      ..color = normalColor.withOpacity(0.5);
    canvas.drawPath(path, paint);
    canvas.drawPath(visayasPath, paint);
    canvas.drawPath(mindanaoPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

