import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class FormatOptionsSection extends StatelessWidget {
  final String selectedFormat;
  final Map<String, dynamic> options;
  final Function(String, dynamic) onOptionChanged;

  const FormatOptionsSection({
    Key? key,
    required this.selectedFormat,
    required this.options,
    required this.onOptionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (selectedFormat.isEmpty) return SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'settings',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                '$selectedFormat Options',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildFormatSpecificOptions(),
        ],
      ),
    );
  }

  Widget _buildFormatSpecificOptions() {
    switch (selectedFormat.toLowerCase()) {
      case 'excel':
        return _buildExcelOptions();
      case 'pdf':
        return _buildPdfOptions();
      case 'csv':
        return _buildCsvOptions();
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildExcelOptions() {
    return Column(
      children: [
        _buildToggleOption(
          'Include Formulas',
          'Preserve all formula calculations',
          'includeFormulas',
          options['includeFormulas'] ?? true,
        ),
        SizedBox(height: 2.h),
        _buildToggleOption(
          'Preserve Hello Kitty Styling',
          'Keep pink theme and custom formatting',
          'preserveStyling',
          options['preserveStyling'] ?? true,
        ),
      ],
    );
  }

  Widget _buildPdfOptions() {
    return Column(
      children: [
        _buildRadioOption(
          'Orientation',
          ['Portrait', 'Landscape'],
          'orientation',
          options['orientation'] ?? 'Portrait',
        ),
        SizedBox(height: 2.h),
        _buildToggleOption(
          'Include Hello Kitty Theme',
          'Add cute decorative elements',
          'includeTheme',
          options['includeTheme'] ?? true,
        ),
      ],
    );
  }

  Widget _buildCsvOptions() {
    return Column(
      children: [
        _buildDropdownOption(
          'Delimiter',
          ['Comma (,)', 'Semicolon (;)', 'Tab', 'Pipe (|)'],
          'delimiter',
          options['delimiter'] ?? 'Comma (,)',
        ),
        SizedBox(height: 2.h),
        _buildDropdownOption(
          'Encoding',
          ['UTF-8', 'UTF-16', 'ASCII'],
          'encoding',
          options['encoding'] ?? 'UTF-8',
        ),
      ],
    );
  }

  Widget _buildToggleOption(
      String title, String subtitle, String key, bool value) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                subtitle,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: (newValue) => onOptionChanged(key, newValue),
          activeColor: AppTheme.lightTheme.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildRadioOption(
      String title, List<String> options, String key, String selectedValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: options.map((option) {
            final isSelected = option == selectedValue;
            return Expanded(
              child: GestureDetector(
                onTap: () => onOptionChanged(key, option),
                child: Container(
                  margin:
                      EdgeInsets.only(right: option != options.last ? 2.w : 0),
                  padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      option,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight:
                            isSelected ? FontWeight.w500 : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDropdownOption(
      String title, List<String> options, String key, String selectedValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedValue,
              isExpanded: true,
              icon: CustomIconWidget(
                iconName: 'keyboard_arrow_down',
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
                size: 5.w,
              ),
              items: options.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  onOptionChanged(key, newValue);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
