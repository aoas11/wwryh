import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RowActionsWidget extends StatelessWidget {
  final int rowIndex;
  final VoidCallback onDuplicate;
  final VoidCallback onAddNote;
  final VoidCallback onSetDeadline;
  final VoidCallback onDelete;
  final VoidCallback onClose;

  const RowActionsWidget({
    Key? key,
    required this.rowIndex,
    required this.onDuplicate,
    required this.onAddNote,
    required this.onSetDeadline,
    required this.onDelete,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60.w,
      height: 6.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8.0,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: 'content_copy',
              label: 'Duplicate',
              onTap: () {
                onDuplicate();
                onClose();
              },
            ),
          ),
          Container(
            width: 1,
            height: 4.h,
            color: AppTheme.borderLight,
          ),
          Expanded(
            child: _buildActionButton(
              icon: 'note_add',
              label: 'Note',
              onTap: () {
                onAddNote();
                onClose();
              },
            ),
          ),
          Container(
            width: 1,
            height: 4.h,
            color: AppTheme.borderLight,
          ),
          Expanded(
            child: _buildActionButton(
              icon: 'schedule',
              label: 'Deadline',
              onTap: () {
                onSetDeadline();
                onClose();
              },
            ),
          ),
          Container(
            width: 1,
            height: 4.h,
            color: AppTheme.borderLight,
          ),
          Expanded(
            child: _buildActionButton(
              icon: 'delete',
              label: 'Delete',
              onTap: () {
                onDelete();
                onClose();
              },
              isDestructive: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: isDestructive
                  ? AppTheme.errorLight
                  : AppTheme.lightTheme.colorScheme.primary,
              size: 5.w,
            ),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: isDestructive
                    ? AppTheme.errorLight
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
