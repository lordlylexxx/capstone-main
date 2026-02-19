import 'package:flutter/material.dart';
import 'package:mycapstone_project/app_theme.dart';

/// Structured Data Table Component for Patient Records
/// Features: Search, Pagination, Theme-aware, Responsive
/// Optimized for dark theme with improved visibility
class PatientDataTable extends StatefulWidget {
  // Data
  final List<Map<String, dynamic>> data;
  final List<TableColumn> columns;
  
  // Search
  final String searchHint;
  final ValueChanged<String>? onSearch;
  
  // Pagination
  final int rowsPerPage;
  final bool showPagination;
  
  // Actions
  final ValueChanged<Map<String, dynamic>>? onRowTap;
  final ValueChanged<Map<String, dynamic>>? onEdit;
  final ValueChanged<Map<String, dynamic>>? onDelete;
  final ValueChanged<Map<String, dynamic>>? onView;
  
  // Loading
  final bool isLoading;

  const PatientDataTable({
    super.key,
    required this.data,
    required this.columns,
    this.searchHint = 'Search...',
    this.onSearch,
    this.rowsPerPage = 10,
    this.showPagination = true,
    this.onRowTap,
    this.onEdit,
    this.onDelete,
    this.onView,
    this.isLoading = false,
  });

  @override
  State<PatientDataTable> createState() => _PatientDataTableState();
}

class _PatientDataTableState extends State<PatientDataTable> {
  String _searchQuery = '';
  int _currentPage = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredData {
    if (_searchQuery.isEmpty) {
      return widget.data;
    }
    return widget.data.where((row) {
      return row.values.any((value) {
        if (value == null) return false;
        return value.toString().toLowerCase().contains(_searchQuery.toLowerCase());
      });
    }).toList();
  }

  List<Map<String, dynamic>> get _paginatedData {
    if (!widget.showPagination) return _filteredData;
    
    final start = _currentPage * widget.rowsPerPage;
    final end = start + widget.rowsPerPage;
    
    if (start >= _filteredData.length) {
      return [];
    }
    
    return _filteredData.sublist(
      start, 
      end > _filteredData.length ? _filteredData.length : end
    );
  }

  int get _totalPages => (widget.data.length / widget.rowsPerPage).ceil();

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _currentPage = 0;
    });
    widget.onSearch?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    // Use dark theme colors for consistency with the app's dark mode
    final backgroundColor = AppTheme.mandatoryBackground;
    final cardBg = const Color(0xFF1E2A47); // Slightly lighter than background
    final textPrimary = Colors.white;
    final textSecondary = Colors.white70;
    final borderColor = AppTheme.primaryAqua.withOpacity(0.3);
    final headerBg = AppTheme.primaryAqua.withOpacity(0.15);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          _buildSearchBar(context, textSecondary, backgroundColor),
          
          // Table
          _buildTable(context, textPrimary, textSecondary, borderColor, headerBg),
          
          // Pagination
          if (widget.showPagination && _filteredData.isNotEmpty)
            _buildPagination(context, textSecondary, cardBg),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, Color textSecondary, Color backgroundColor) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.5),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.primaryAqua.withOpacity(0.2),
          ),
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLarge)),
      ),
      child: Row(
        children: [
          // Title
          Text(
            '${widget.data.length} Records',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          // Search Field
          SizedBox(
            width: 300,
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                prefixIcon: Icon(Icons.search, size: 20, color: AppTheme.primaryAqua),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingM,
                  vertical: AppTheme.spacingS,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: BorderSide(color: AppTheme.primaryAqua.withOpacity(0.5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: BorderSide(color: AppTheme.primaryAqua.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: const BorderSide(color: AppTheme.primaryAqua, width: 2),
                ),
                filled: true,
                fillColor: AppTheme.mandatoryBackground.withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(
    BuildContext context, 
    Color textPrimary, 
    Color textSecondary,
    Color borderColor,
    Color headerBg,
  ) {
    if (widget.isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryAqua),
        ),
      );
    }

    if (_filteredData.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 48,
                color: textSecondary,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                _searchQuery.isNotEmpty 
                    ? 'No results found for "$_searchQuery"' 
                    : 'No records found',
                style: TextStyle(color: textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(headerBg),
          dataRowColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return AppTheme.primaryAqua.withOpacity(0.1);
            }
            if (states.contains(WidgetState.selected)) {
              return AppTheme.primaryAqua.withOpacity(0.15);
            }
            return Colors.transparent;
          }),
          border: TableBorder(
            horizontalInside: BorderSide(
              color: borderColor.withOpacity(0.3),
              width: 1,
            ),
            verticalInside: BorderSide(
              color: borderColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          columnSpacing: AppTheme.spacingL,
          horizontalMargin: AppTheme.spacingM,
          columns: widget.columns.map((col) {
            return DataColumn(
              label: Text(
                col.label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                  fontSize: 14,
                ),
              ),
            );
          }).toList(),
          rows: _paginatedData.map((row) {
            return DataRow(
              onSelectChanged: (_) => widget.onRowTap?.call(row),
              cells: widget.columns.map((col) {
                final value = row[col.key];
                return DataCell(
                  _buildCellContent(context, col, value, textPrimary, textSecondary),
                );
              }).toList(),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCellContent(
    BuildContext context,
    TableColumn col,
    dynamic value,
    Color textPrimary,
    Color textSecondary,
  ) {
    // Custom cell builder
    if (col.customBuilder != null) {
      return col.customBuilder!(context, value, row: widget.data.firstWhere(
        (r) => r.values.contains(value),
        orElse: () => {},
      ));
    }

    // Status chip
    if (col.isStatus) {
      return _buildStatusChip(context, value?.toString() ?? '');
    }

    // Action buttons
    if (col.isAction) {
      return _buildActionButtons(context, value);
    }

    // Date formatting
    if (col.isDate && value != null) {
      return Text(
        _formatDate(value.toString()),
        style: TextStyle(color: textSecondary),
      );
    }

    // Default text
    return Text(
      value?.toString() ?? '-',
      style: TextStyle(color: textPrimary, fontSize: 14),
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    Color chipColor;
    IconData? icon;

    switch (status.toLowerCase()) {
      case 'active':
      case 'controlled':
      case 'completed':
      case 'verified':
        chipColor = AppTheme.success;
        icon = Icons.check_circle;
        break;
      case 'critical':
        chipColor = AppTheme.error;
        icon = Icons.error;
        break;
      case 'needs monitoring':
      case 'under treatment':
      case 'pending':
        chipColor = AppTheme.warning;
        icon = Icons.warning;
        break;
      default:
        chipColor = AppTheme.info;
        icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: chipColor),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: TextStyle(
              color: chipColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Map<String, dynamic> row) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.onView != null)
          _buildActionButton(
            icon: Icons.visibility, 
            tooltip: 'View', 
            color: AppTheme.info,
            onPressed: () => widget.onView?.call(row),
          ),
        if (widget.onEdit != null)
          _buildActionButton(
            icon: Icons.edit, 
            tooltip: 'Edit', 
            color: AppTheme.warning,
            onPressed: () => widget.onEdit?.call(row),
          ),
        if (widget.onDelete != null)
          _buildActionButton(
            icon: Icons.delete, 
            tooltip: 'Delete', 
            color: AppTheme.error,
            onPressed: () => widget.onDelete?.call(row),
          ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(6),
          hoverColor: color.withOpacity(0.1),
          child: Container(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildPagination(BuildContext context, Color textSecondary, Color cardBg) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.mandatoryBackground.withOpacity(0.5),
        border: Border(
          top: BorderSide(
            color: AppTheme.primaryAqua.withOpacity(0.2),
          ),
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTheme.radiusLarge)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Showing text
          Text(
            'Showing ${_currentPage * widget.rowsPerPage + 1}-${(_currentPage + 1) * widget.rowsPerPage > _filteredData.length ? _filteredData.length : (_currentPage + 1) * widget.rowsPerPage} of ${_filteredData.length}',
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
          
          // Page controls
          Row(
            children: [
              // Previous button
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage--)
                    : null,
                tooltip: 'Previous page',
                color: _currentPage > 0 ? AppTheme.primaryAqua : Colors.white38,
              ),
              
              // Page indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAqua.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryAqua.withOpacity(0.3)),
                ),
                child: Text(
                  'Page ${_currentPage + 1} of $_totalPages',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              
              // Next button
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _currentPage < _totalPages - 1
                    ? () => setState(() => _currentPage++)
                    : null,
                tooltip: 'Next page',
                color: _currentPage < _totalPages - 1 ? AppTheme.primaryAqua : Colors.white38,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.month}/${date.day}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}

/// Table column configuration
class TableColumn {
  final String key;
  final String label;
  final bool isStatus;
  final bool isAction;
  final bool isDate;
  final Widget Function(BuildContext context, dynamic value, {Map<String, dynamic>? row})? customBuilder;

  const TableColumn({
    required this.key,
    required this.label,
    this.isStatus = false,
    this.isAction = false,
    this.isDate = false,
    this.customBuilder,
  });
}

/// Quick table for common patient data
class PatientTable extends StatelessWidget {
  final List<Map<String, dynamic>> patients;
  final bool isLoading;
  final ValueChanged<Map<String, dynamic>>? onView;
  final ValueChanged<Map<String, dynamic>>? onEdit;
  final ValueChanged<Map<String, dynamic>>? onDelete;

  const PatientTable({
    super.key,
    required this.patients,
    this.isLoading = false,
    this.onView,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return PatientDataTable(
      data: patients,
      columns: const [
        TableColumn(key: 'id', label: 'ID'),
        TableColumn(key: 'name', label: 'Patient Name'),
        TableColumn(key: 'age', label: 'Age'),
        TableColumn(key: 'gender', label: 'Gender'),
        TableColumn(key: 'condition', label: 'Condition', isStatus: true),
        TableColumn(key: 'lastVisit', label: 'Last Visit', isDate: true),
        TableColumn(key: 'actions', label: 'Actions', isAction: true),
      ],
      searchHint: 'Search patients...',
      isLoading: isLoading,
      onView: onView,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }
}

