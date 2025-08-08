import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SpreadsheetCellWidget extends StatelessWidget {
  final dynamic value;
  final String columnType;
  final bool isEditing;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Function(String)? onChanged;
  final bool isSelected;

  const SpreadsheetCellWidget({
    Key? key,
    required this.value,
    required this.columnType,
    required this.isEditing,
    required this.onTap,
    this.onLongPress,
    this.onChanged,
    this.isSelected = false,
  }) : super(key: key);

  Widget _buildCellContent() {
    switch (columnType.toLowerCase()) {
      case 'yes/no':
        return Center(
          child: CustomIconWidget(
            iconName: (value == true || value == 'Yes')
                ? 'favorite'
                : 'favorite_border',
            color: (value == true || value == 'Yes')
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.textSecondaryLight,
            size: 5.w,
          ),
        );
      case 'currency':
        return Center(
          child: Text(
            value?.toString() ?? '\$0.00',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimaryLight,
            ),
            textAlign: TextAlign.center,
          ),
        );
      case 'url':
        return Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: 'link',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 4.w,
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: Text(
                  value?.toString() ?? '',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      case 'photo':
        return value != null
            ? Center(
                child: CustomIconWidget(
                  iconName: 'photo',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 5.w,
                ),
              )
            : Center(
                child: CustomIconWidget(
                  iconName: 'add_a_photo',
                  color: AppTheme.textSecondaryLight,
                  size: 5.w,
                ),
              );
      case 'status':
        return Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: _getStatusColor(value?.toString()),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Text(
              value?.toString() ?? 'Pending',
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      default:
        return isEditing
            ? TextField(
                controller:
                    TextEditingController(text: value?.toString() ?? ''),
                onChanged: onChanged,
                style: AppTheme.lightTheme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 2.w),
                ),
                autofocus: true,
              )
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                child: Text(
                  value?.toString() ?? '',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textPrimaryLight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return AppTheme.successLight;
      case 'in progress':
        return AppTheme.warningLight;
      case 'pending':
        return AppTheme.textSecondaryLight;
      case 'cancelled':
        return AppTheme.errorLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 25.w,
        height: 6.h,
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primaryContainer
                  .withValues(alpha: 0.3)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.borderLight,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: _buildCellContent(),
      ),
    );
  }
}
