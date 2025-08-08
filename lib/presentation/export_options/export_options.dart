import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/export_progress_dialog.dart';
import './widgets/export_range_selector.dart';
import './widgets/format_options_section.dart';
import './widgets/format_selection_card.dart';
import './widgets/preview_section.dart';
import './widgets/sharing_options_dialog.dart';

class ExportOptions extends StatefulWidget {
  const ExportOptions({Key? key}) : super(key: key);

  @override
  State<ExportOptions> createState() => _ExportOptionsState();
}

class _ExportOptionsState extends State<ExportOptions> {
  String _selectedFormat = '';
  String _selectedRange = 'all';
  String _sheetName = 'Hello Kitty Budget';
  bool _isExporting = false;

  final Map<String, dynamic> _formatOptions = {
    'includeFormulas': true,
    'preserveStyling': true,
    'orientation': 'Portrait',
    'includeTheme': true,
    'delimiter': 'Comma (,)',
    'encoding': 'UTF-8',
  };

  final List<Map<String, dynamic>> _exportFormats = [
    {
      'id': 'excel',
      'title': 'Excel (.xlsx)',
      'subtitle': 'Microsoft Excel format with formulas',
      'icon': 'table_chart',
    },
    {
      'id': 'csv',
      'title': 'CSV (.csv)',
      'subtitle': 'Comma-separated values for data import',
      'icon': 'grid_on',
    },
    {
      'id': 'pdf',
      'title': 'PDF (.pdf)',
      'subtitle': 'Portable document with Hello Kitty styling',
      'icon': 'picture_as_pdf',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 2.h),
                  _buildFormatSelection(),
                  FormatOptionsSection(
                    selectedFormat: _selectedFormat,
                    options: _formatOptions,
                    onOptionChanged: _handleOptionChanged,
                  ),
                  PreviewSection(
                    selectedFormat: _selectedFormat,
                    options: _formatOptions,
                  ),
                  ExportRangeSelector(
                    selectedRange: _selectedRange,
                    onRangeChanged: (range) {
                      setState(() {
                        _selectedRange = range;
                      });
                    },
                  ),
                  SizedBox(height: 3.h),
                  _buildExportButton(),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle indicator
          Container(
            width: 10.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(0.25.h),
            ),
          ),
          SizedBox(height: 2.h),

          // Header content
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Export Sheet',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      _sheetName,
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.7),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: CustomIconWidget(
                  iconName: 'close',
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.6),
                  size: 6.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormatSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: 'file_download',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Text(
              'Select Format',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        ..._exportFormats
            .map((format) => FormatSelectionCard(
                  title: format['title'] as String,
                  subtitle: format['subtitle'] as String,
                  iconName: format['icon'] as String,
                  isSelected: _selectedFormat == format['id'],
                  onTap: () => _handleFormatSelection(format['id'] as String),
                ))
            .toList(),
      ],
    );
  }

  Widget _buildExportButton() {
    final isEnabled = _selectedFormat.isNotEmpty && !_isExporting;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled ? _handleExport : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 2.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: isEnabled ? 2 : 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isExporting) ...[
              SizedBox(
                width: 5.w,
                height: 5.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 3.w),
            ] else ...[
              CustomIconWidget(
                iconName: 'pets',
                color: Colors.white,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
            ],
            Text(
              _isExporting ? 'Exporting...' : 'Export $_selectedFormat',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleFormatSelection(String formatId) {
    setState(() {
      _selectedFormat = formatId;
    });
  }

  void _handleOptionChanged(String key, dynamic value) {
    setState(() {
      _formatOptions[key] = value;
    });
  }

  void _handleExport() {
    if (_selectedFormat.isEmpty) return;

    setState(() {
      _isExporting = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ExportProgressDialog(
        format: _selectedFormat.toUpperCase(),
        onComplete: _handleExportComplete,
        onError: _handleExportError,
      ),
    );
  }

  void _handleExportComplete() {
    setState(() {
      _isExporting = false;
    });

    Navigator.pop(context); // Close progress dialog

    final fileName =
        '${_sheetName.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.$_selectedFormat';

    showDialog(
      context: context,
      builder: (context) => SharingOptionsDialog(
        fileName: fileName,
        onClose: () {
          Navigator.pop(context); // Close sharing dialog
          Navigator.pop(context); // Close export options
        },
      ),
    );
  }

  void _handleExportError() {
    setState(() {
      _isExporting = false;
    });

    Navigator.pop(context); // Close progress dialog

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'error',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                'Export failed. Please try again!',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: EdgeInsets.all(4.w),
      ),
    );
  }
}
