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
      return Container(
        padding: EdgeInsets.all(4.w),
        child: Center(
          child: Column(
            children: [
              CustomIconWidget(
                iconName: 'notifications_none',
                color: AppTheme.textSecondaryLight,
                size: 32,
              ),
              SizedBox(height: 1.h),
              Text(
                'No recent activity',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'timeline',
                  color: AppTheme.primaryLight,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Recent Activity',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: activities.length,
              separatorBuilder: (context, index) => Divider(
                color: AppTheme.borderLight,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final activity = activities[index];
                return _buildActivityItem(activity);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final String type = activity['type'] ?? 'unknown';
    final String userName = activity['userName'] ?? 'Unknown User';
    final String noteName = activity['noteName'] ?? 'Unknown Note';
    final String timestamp = _formatTimestamp(activity['timestamp']);
    final String? userAvatar = activity['userAvatar'];

    IconData activityIcon;
    Color activityColor;
    String activityText;

    switch (type) {
      case 'created':
        activityIcon = Icons.add_circle_outline;
        activityColor = AppTheme.successLight;
        activityText = '$userName created "$noteName"';
        break;
      case 'edited':
        activityIcon = Icons.edit_outlined;
        activityColor = AppTheme.primaryLight;
        activityText = '$userName edited "$noteName"';
        break;
      case 'shared':
        activityIcon = Icons.share_outlined;
        activityColor = AppTheme.primaryLight;
        activityText = '$userName shared "$noteName"';
        break;
      case 'commented':
        activityIcon = Icons.comment_outlined;
        activityColor = AppTheme.primaryLight;
        activityText = '$userName commented on "$noteName"';
        break;
      case 'pinned':
        activityIcon = Icons.star_outline;
        activityColor = AppTheme.warningLight;
        activityText = '$userName pinned "$noteName"';
        break;
      case 'archived':
        activityIcon = Icons.archive_outlined;
        activityColor = AppTheme.textSecondaryLight;
        activityText = '$userName archived "$noteName"';
        break;
      default:
        activityIcon = Icons.info_outline;
        activityColor = AppTheme.textSecondaryLight;
        activityText = '$userName performed an action on "$noteName"';
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryLight,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: userAvatar != null
                      ? CustomImageWidget(
                          imageUrl: userAvatar,
                          width: 10.w,
                          height: 10.w,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: AppTheme.primaryLight.withValues(alpha: 0.1),
                          child: CustomIconWidget(
                            iconName: 'person',
                            color: AppTheme.primaryLight,
                            size: 20,
                          ),
                        ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 4.w,
                  height: 4.w,
                  decoration: BoxDecoration(
                    color: activityColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    activityIcon,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activityText,
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textPrimaryLight,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 0.5.h),
                Text(
                  timestamp,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Unknown time';

    try {
      DateTime dateTime;
      if (timestamp is String) {
        dateTime = DateTime.parse(timestamp);
      } else if (timestamp is DateTime) {
        dateTime = timestamp;
      } else {
        return 'Unknown time';
      }

      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }
    } catch (e) {
      return 'Unknown time';
    }
  }
}
