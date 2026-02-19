import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';

/// Disease Tracking Chart Component
/// Standardized charts with theme support and animations
class DiseaseChartCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final Widget chart;
  final List<ChartFilter>? filters;
  final ValueChanged<String>? onFilterChanged;
  final String? selectedFilter;
  /// Delay in milliseconds before starting animation
  final int animationDelay;

  const DiseaseChartCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.chart,
    this.filters,
    this.onFilterChanged,
    this.selectedFilter,
    this.animationDelay = 0,
  });

  @override
  State<DiseaseChartCard> createState() => _DiseaseChartCardState();
}

class _DiseaseChartCardState extends State<DiseaseChartCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    // Start animation after build with optional delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(Duration(milliseconds: widget.animationDelay), () {
        if (mounted) {
          _animationController.forward();
        }
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCardBackground : AppTheme.lightCardBackground;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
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
              _buildHeader(context, textPrimary, primaryColor),
              const SizedBox(height: AppTheme.spacingL),
              
              // Chart
              SizedBox(
                height: 250,
                child: widget.chart,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color textPrimary, Color primaryColor) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              if (widget.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.mutedCoolGray,
                  ),
                ),
              ],
            ],
          ),
        ),
        
        // Filters
        if (widget.filters != null && widget.filters!.isNotEmpty)
          _buildFilterDropdown(context, primaryColor),
      ],
    );
  }

  Widget _buildFilterDropdown(BuildContext context, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: primaryColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: widget.selectedFilter ?? widget.filters!.first.value,
          items: widget.filters!.map((filter) {
            return DropdownMenuItem(
              value: filter.value,
              child: Text(
                filter.label,
                style: const TextStyle(fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: (value) {
            widget.onFilterChanged?.call(value!);
          },
          icon: Icon(Icons.arrow_drop_down, color: primaryColor),
        ),
      ),
    );
  }
}

/// Filter option for charts
class ChartFilter {
  final String value;
  final String label;

  const ChartFilter({required this.value, required this.label});
}

/// Standardized header for disease tracking pages
class DiseaseTrackingHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final VoidCallback? onRefresh;

  const DiseaseTrackingHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actions != null) ...actions!,
          if (onRefresh != null)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: onRefresh,
            ),
        ],
      ),
    );
  }
}

/// Filter/Search bar for disease tracking
class DiseaseFilterBar extends StatelessWidget {
  final String searchHint;
  final ValueChanged<String>? onSearch;
  final List<ChartFilter>? filters;
  final ValueChanged<String>? onFilterChanged;
  final String? selectedFilter;
  final List<Widget>? extraFilters;

  const DiseaseFilterBar({
    super.key,
    this.searchHint = 'Search...',
    this.onSearch,
    this.filters,
    this.onFilterChanged,
    this.selectedFilter,
    this.extraFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCardBackground : AppTheme.lightCardBackground;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          // Search field
          Expanded(
            flex: 2,
            child: TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: searchHint,
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingM,
                  vertical: AppTheme.spacingS,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: AppTheme.spacingM),
          
          // Filters
          if (filters != null && filters!.isNotEmpty) ...[
            ...filters!.map((filter) {
              final isSelected = selectedFilter == filter.value;
              return Padding(
                padding: const EdgeInsets.only(right: AppTheme.spacingS),
                child: FilterChip(
                  label: Text(filter.label),
                  selected: isSelected,
                  onSelected: (_) => onFilterChanged?.call(filter.value),
                  selectedColor: primaryColor.withOpacity(0.2),
                  checkmarkColor: primaryColor,
                ),
              );
            }),
          ],
          
          // Extra filters
          if (extraFilters != null) ...extraFilters!,
        ],
      ),
    );
  }
}

/// Animated chart wrapper with loading state
/// Provides smooth load transitions for charts
class AnimatedChart extends StatefulWidget {
  final Widget chart;
  final bool isLoading;
  final double height;
  /// Delay in milliseconds before starting animation
  final int animationDelay;

  const AnimatedChart({
    super.key,
    required this.chart,
    this.isLoading = false,
    this.height = 250,
    this.animationDelay = 0,
  });

  @override
  State<AnimatedChart> createState() => _AnimatedChartState();
}

class _AnimatedChartState extends State<AnimatedChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    
    // Start animation after delay
    Future.delayed(Duration(milliseconds: widget.animationDelay), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void didUpdateWidget(AnimatedChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading && !widget.isLoading) {
      _controller.reset();
      Future.delayed(Duration(milliseconds: widget.animationDelay), () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: widget.chart,
          ),
        );
      },
    );
  }
}

/// Summary stats row for disease tracking
class DiseaseStatsRow extends StatelessWidget {
  final List<DiseaseStat> stats;

  const DiseaseStatsRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stats.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppTheme.spacingM),
        itemBuilder: (context, index) {
          return _buildStatCard(context, stats[index]);
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, DiseaseStat stat) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCardBackground : AppTheme.lightCardBackground;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return Container(
      width: 180,
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: stat.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Icon(stat.icon, color: stat.color, size: 24),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  stat.value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: stat.color,
                  ),
                ),
                Text(
                  stat.label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mutedCoolGray,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Disease stat data model
class DiseaseStat {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const DiseaseStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });
}

