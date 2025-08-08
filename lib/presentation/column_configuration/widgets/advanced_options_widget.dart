import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AdvancedOptionsWidget extends StatelessWidget {
  final bool isRequired;
  final String defaultValue;
  final String validationRule;
  final Function(bool) onRequiredChanged;
  final Function(String) onDefaultValueChanged;
  final Function(String) onValidationRuleChanged;

  const AdvancedOptionsWidget({
    Key? key,
    required this.isRequired,
    required this.defaultValue,
    required this.validationRule,
    required this.onRequiredChanged,
    required this.onDefaultValueChanged,
    required this.onValidationRuleChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<String> validationRules = [
      'None',
      'Required',
      'Email Format',
      'Phone Number',
      'URL Format',
      'Minimum Length',
      'Maximum Length',
      'Number Range',
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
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
                'Advanced Options',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Required Field',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Users must fill this field',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isRequired,
                onChanged: onRequiredChanged,
                activeColor: AppTheme.lightTheme.colorScheme.primary,
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Text(
            'Default Value',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          TextField(
            onChanged: onDefaultValueChanged,
            decoration: InputDecoration(
              hintText: 'Enter default value (optional)',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'edit',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 5.w,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.5),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  width: 2.0,
                ),
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'Validation Rule',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.5),
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: validationRule.isEmpty ? 'None' : validationRule,
                isExpanded: true,
                icon: CustomIconWidget(
                  iconName: 'keyboard_arrow_down',
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7),
                  size: 5.w,
                ),
                items: validationRules.map((String rule) {
                  return DropdownMenuItem<String>(
                    value: rule,
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: _getValidationIcon(rule),
                          color: AppTheme.lightTheme.colorScheme.primary,
                          size: 4.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          rule,
                          style: AppTheme.lightTheme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    onValidationRuleChanged(newValue == 'None' ? '' : newValue);
                  }
                },
              ),
            ),
          ),
          if (validationRule.isNotEmpty && validationRule != 'None') ...[
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'info',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      _getValidationDescription(validationRule),
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getValidationIcon(String rule) {
    switch (rule) {
      case 'Required':
        return 'star';
      case 'Email Format':
        return 'email';
      case 'Phone Number':
        return 'phone';
      case 'URL Format':
        return 'link';
      case 'Minimum Length':
        return 'short_text';
      case 'Maximum Length':
        return 'text_fields';
      case 'Number Range':
        return 'numbers';
      default:
        return 'check_circle';
    }
  }

  String _getValidationDescription(String rule) {
    switch (rule) {
      case 'Required':
        return 'This field must be filled before saving';
      case 'Email Format':
        return 'Must be a valid email address format';
      case 'Phone Number':
        return 'Must be a valid phone number format';
      case 'URL Format':
        return 'Must be a valid website URL';
      case 'Minimum Length':
        return 'Must have minimum number of characters';
      case 'Maximum Length':
        return 'Cannot exceed maximum character limit';
      case 'Number Range':
        return 'Must be within specified number range';
      default:
        return 'No validation applied';
    }
  }
}
