import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ActivityFeedWidget extends StatelessWidget {
  final List<Map<String, dynamic>> activities;

  const ActivityFeedWidget({
    Key? key,
    required this.activities,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'history',
                  color: AppTheme.primaryLight,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Recent Activity',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            color: AppTheme.borderLight,
            height: 1,
            indent: 4.w,
            endIndent: 4.w,
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(4.w),
            itemCount: activities.length > 5 ? 5 : activities.length,
            separatorBuilder: (context, index) => SizedBox(height: 2.h),
            itemBuilder: (context, index) {
              final activity = activities[index];
              return _buildActivityItem(activity);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Activity icon
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(
            color: _getActivityColor(activity["type"] as String)
                .withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: _getActivityIcon(activity["type"] as String),
              color: _getActivityColor(activity["type"] as String),
              size: 16,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity["message"] as String,
                style: AppTheme.lightTheme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 0.5.h),
              Row(
                children: [
                  Text(
                    activity["timestamp"] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryLight,
                    ),
                  ),
                  if (activity["sheetName"] != null) ...[
                    Text(
                      ' • ',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryLight,
                      ),
                    ),
                    Text(
                      activity["sheetName"] as String,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        // Hello Kitty timestamp decoration
        CustomIconWidget(
          iconName: 'favorite',
          color: AppTheme.primaryLight.withValues(alpha: 0.3),
          size: 12,
        ),
      ],
    );
  }

  String _getActivityIcon(String type) {
    switch (type) {
      case 'created':
        return 'add_circle';
      case 'edited':
        return 'edit';
      case 'shared':
        return 'share';
      case 'commented':
        return 'chat_bubble';
      case 'deleted':
        return 'delete';
      default:
        return 'info';
    }
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case 'created':
        return AppTheme.successLight;
      case 'edited':
        return AppTheme.primaryLight;
      case 'shared':
        return Colors.blue.shade400;
      case 'commented':
        return Colors.orange.shade400;
      case 'deleted':
        return Colors.red.shade400;
      default:
        return AppTheme.textSecondaryLight;
    }
  }
}
