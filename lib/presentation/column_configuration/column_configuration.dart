import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/kawaii_success_widget.dart';
import './widgets/advanced_options_widget.dart';
import './widgets/column_preview_widget.dart';
import './widgets/column_type_card.dart';
import './widgets/currency_options_widget.dart';
import './widgets/dropdown_options_widget.dart';
import './widgets/photo_options_widget.dart';

class ColumnConfiguration extends StatefulWidget {
  const ColumnConfiguration({Key? key}) : super(key: key);

  @override
  State<ColumnConfiguration> createState() => _ColumnConfigurationState();
}

class _ColumnConfigurationState extends State<ColumnConfiguration> {
  final TextEditingController _columnNameController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedColumnType = 'text';
  bool _isColumnVisible = true;
  bool _hasUnsavedChanges = false;

  // Currency options
  String _selectedCurrencySymbol = '\$';
  bool _currencyConversionEnabled = false;

  // Dropdown options
  List<String> _dropdownItems = ['Option 1', 'Option 2', 'Option 3'];

  // Photo options
  String _selectedPhotoSize = 'medium';
  String _selectedPhotoQuality = 'medium';

  // Advanced options
  bool _isRequired = false;
  String _defaultValue = '';
  String _validationRule = '';

  final List<Map<String, dynamic>> _columnTypes = [
    {
      'type': 'text',
      'title': 'Text',
      'icon': 'text_fields',
      'description': 'Simple text input with Hello Kitty speech bubble style'
    },
    {
      'type': 'number',
      'title': 'Number',
      'icon': 'calculate',
      'description': 'Numeric input with calculator icon'
    },
    {
      'type': 'currency',
      'title': 'Currency',
      'icon': 'attach_money',
      'description': 'Money values with symbol and conversion'
    },
    {
      'type': 'dropdown',
      'title': 'Dropdown',
      'icon': 'arrow_drop_down',
      'description': 'Selection from custom list items'
    },
    {
      'type': 'photo',
      'title': 'Photo',
      'icon': 'camera_alt',
      'description': 'Image attachment with preview capabilities'
    },
    {
      'type': 'formula',
      'title': 'Formula',
      'icon': 'functions',
      'description': 'Auto-calculation with math symbols'
    },
    {
      'type': 'yesno',
      'title': 'Yes/No',
      'icon': 'toggle_on',
      'description': 'Boolean toggle with Hello Kitty styling'
    },
    {
      'type': 'phone',
      'title': 'Phone',
      'icon': 'phone',
      'description': 'Phone number with validation'
    },
    {
      'type': 'website',
      'title': 'Website',
      'icon': 'link',
      'description': 'Clickable URL links'
    },
    {
      'type': 'status',
      'title': 'Status',
      'icon': 'flag',
      'description': 'Status dropdown with color coding'
    },
    {
      'type': 'unit',
      'title': 'Unit',
      'icon': 'straighten',
      'description': 'Measurement with unit display'
    },
    {
      'type': 'label',
      'title': 'Label',
      'icon': 'label',
      'description': 'Label with popup selection'
    },
    {
      'type': 'generic',
      'title': 'Generic',
      'icon': 'input',
      'description': 'Flexible input for any data type'
    },
  ];

  @override
  void initState() {
    super.initState();
    _columnNameController.text = 'New Column';
    _columnNameController.addListener(_onColumnNameChanged);
  }

  void _onColumnNameChanged() {
    setState(() {
      _hasUnsavedChanges = true;
    });
  }

  void _onColumnTypeSelected(String type) {
    setState(() {
      _selectedColumnType = type;
      _hasUnsavedChanges = true;
    });
  }

  void _onVisibilityToggled(bool visible) {
    setState(() {
      _isColumnVisible = visible;
      _hasUnsavedChanges = true;
    });
  }

  String _getColumnTypeIcon(String type) {
    final columnType = _columnTypes.firstWhere(
      (element) => element['type'] == type,
      orElse: () => _columnTypes.first,
    );
    return columnType['icon'];
  }

  String _getColumnTypeTitle(String type) {
    final columnType = _columnTypes.firstWhere(
      (element) => element['type'] == type,
      orElse: () => _columnTypes.first,
    );
    return columnType['title'];
  }

  Widget _buildTypeSpecificOptions() {
    switch (_selectedColumnType) {
      case 'currency':
        return CurrencyOptionsWidget(
          selectedSymbol: _selectedCurrencySymbol,
          conversionEnabled: _currencyConversionEnabled,
          onSymbolChanged: (symbol) {
            setState(() {
              _selectedCurrencySymbol = symbol;
              _hasUnsavedChanges = true;
            });
          },
          onConversionToggled: (enabled) {
            setState(() {
              _currencyConversionEnabled = enabled;
              _hasUnsavedChanges = true;
            });
          },
        );
      case 'dropdown':
        return DropdownOptionsWidget(
          items: _dropdownItems,
          onItemsChanged: (items) {
            setState(() {
              _dropdownItems = items;
              _hasUnsavedChanges = true;
            });
          },
        );
      case 'photo':
        return PhotoOptionsWidget(
          selectedSize: _selectedPhotoSize,
          selectedQuality: _selectedPhotoQuality,
          onSizeChanged: (size) {
            setState(() {
              _selectedPhotoSize = size;
              _hasUnsavedChanges = true;
            });
          },
          onQualityChanged: (quality) {
            setState(() {
              _selectedPhotoQuality = quality;
              _hasUnsavedChanges = true;
            });
          },
        );
      default:
        return SizedBox.shrink();
    }
  }

  void _saveConfiguration() {
    // Show kawaii success message instead of regular snackbar
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: KawaiiSuccessWidget(
            message: 'Column configuration saved successfully! 🎉',
            onDismiss: () {
              Navigator.of(context).pop();
              setState(() {
                _hasUnsavedChanges = false;
              });
              // Navigate back to spreadsheet view
              Navigator.pushReplacementNamed(context, '/spreadsheet-view');
            },
          ),
        );
      },
    );
  }

  void _testColumn() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'preview',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Test Column 🎀',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preview how this column will appear in your spreadsheet: ✨',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              SizedBox(height: 2.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.lightTheme.colorScheme.primaryContainer
                          .withValues(alpha: 0.15),
                      AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.4),
                    width: 2.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(1.5.w),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: CustomIconWidget(
                            iconName: _getColumnTypeIcon(_selectedColumnType),
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 5.w,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            (_columnNameController.text.isEmpty
                                    ? 'Untitled Column'
                                    : _columnNameController.text) +
                                ' 💫',
                            style: AppTheme.lightTheme.textTheme.titleSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Type: ${_getColumnTypeTitle(_selectedColumnType)} 🎯',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (_selectedColumnType == 'currency') ...[
                      SizedBox(height: 1.h),
                      Text(
                        'Currency: $_selectedCurrencySymbol 💰',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                'Close ✨',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        )
            .animate()
            .scale(
              begin: Offset(0.8, 0.8),
              end: Offset(1.0, 1.0),
              duration: 300.ms,
              curve: Curves.easeOut,
            )
            .fadeIn(duration: 200.ms);
      },
    );
  }

  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'warning',
                color: AppTheme.lightTheme.colorScheme.error,
                size: 6.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Unsaved Changes',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            'You have unsaved changes. Do you want to save before leaving?',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Discard',
                style: TextStyle(
                  color: AppTheme.lightTheme.colorScheme.error,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(false);
                _saveConfiguration();
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Row(
            children: [
              Text(
                'Configure Column ',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                ),
              ),
              Text(
                '🎀',
                style: TextStyle(fontSize: 18),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .rotate(
                    begin: 0,
                    end: 0.2,
                    duration: 2000.ms,
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .rotate(
                    begin: 0.2,
                    end: -0.2,
                    duration: 2000.ms,
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .rotate(
                    begin: -0.2,
                    end: 0,
                    duration: 2000.ms,
                    curve: Curves.easeInOut,
                  ),
            ],
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
          elevation: 0,
          leading: IconButton(
            onPressed: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop) {
                Navigator.of(context).pop();
              }
            },
            icon: CustomIconWidget(
              iconName: 'close',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 6.w,
            ),
          ),
          actions: [
            TextButton(
              onPressed: _hasUnsavedChanges ? _saveConfiguration : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Save',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: _hasUnsavedChanges
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onPrimary
                              .withValues(alpha: 0.5),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_hasUnsavedChanges) ...[
                    SizedBox(width: 1.w),
                    Text(
                      '✨',
                      style: TextStyle(fontSize: 12),
                    )
                        .animate(onPlay: (c) => c.repeat())
                        .scale(
                          begin: Offset(1.0, 1.0),
                          end: Offset(1.2, 1.2),
                          duration: 1000.ms,
                        )
                        .then()
                        .scale(
                          begin: Offset(1.2, 1.2),
                          end: Offset(1.0, 1.0),
                          duration: 1000.ms,
                        ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 2.w),
          ],
        ),
        body: SingleChildScrollView(
          controller: _scrollController,
          physics: BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Column Preview Section
              ColumnPreviewWidget(
                columnName: _columnNameController.text,
                columnType: _getColumnTypeTitle(_selectedColumnType),
                iconName: _getColumnTypeIcon(_selectedColumnType),
                isVisible: _isColumnVisible,
              ),

              SizedBox(height: 2.h),

              // Column Name Input
              Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Column Name',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    TextField(
                      controller: _columnNameController,
                      maxLength: 50,
                      decoration: InputDecoration(
                        hintText: 'Enter column name',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(3.w),
                          child: CustomIconWidget(
                            iconName: 'edit',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 5.w,
                          ),
                        ),
                        suffixIcon: _columnNameController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _columnNameController.clear();
                                  setState(() {
                                    _hasUnsavedChanges = true;
                                  });
                                },
                                icon: CustomIconWidget(
                                  iconName: 'clear',
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                  size: 5.w,
                                ),
                              )
                            : null,
                        counterText: '${_columnNameController.text.length}/50',
                        counterStyle:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Column Type Selector
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  'Column Type',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 1.h),

              Container(
                height: 14.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  physics: BouncingScrollPhysics(),
                  itemCount: _columnTypes.length,
                  itemBuilder: (context, index) {
                    final columnType = _columnTypes[index];
                    return ColumnTypeCard(
                      type: columnType['type'],
                      title: columnType['title'],
                      iconName: columnType['icon'],
                      isSelected: _selectedColumnType == columnType['type'],
                      onTap: () => _onColumnTypeSelected(columnType['type']),
                    );
                  },
                ),
              ),

              SizedBox(height: 3.h),

              // Type-specific Options
              _buildTypeSpecificOptions(),

              SizedBox(height: 2.h),

              // Visibility Toggle
              Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName:
                          _isColumnVisible ? 'visibility' : 'visibility_off',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 5.w,
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Column Visibility',
                            style: AppTheme.lightTheme.textTheme.titleSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            _isColumnVisible
                                ? 'Visible in spreadsheet'
                                : 'Hidden from view',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isColumnVisible,
                      onChanged: _onVisibilityToggled,
                      activeColor: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),

              // Advanced Options
              AdvancedOptionsWidget(
                isRequired: _isRequired,
                defaultValue: _defaultValue,
                validationRule: _validationRule,
                onRequiredChanged: (required) {
                  setState(() {
                    _isRequired = required;
                    _hasUnsavedChanges = true;
                  });
                },
                onDefaultValueChanged: (value) {
                  setState(() {
                    _defaultValue = value;
                    _hasUnsavedChanges = true;
                  });
                },
                onValidationRuleChanged: (rule) {
                  setState(() {
                    _validationRule = rule;
                    _hasUnsavedChanges = true;
                  });
                },
              ),

              SizedBox(height: 3.h),

              // Test Column Button
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                child: OutlinedButton(
                  onPressed: _testColumn,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    side: BorderSide(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'preview',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 5.w,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Test Column',
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8.0,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: ElevatedButton(
              onPressed: _saveConfiguration,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                elevation: 2.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'save',
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    size: 5.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Save Configuration',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _columnNameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
