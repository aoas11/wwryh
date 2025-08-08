import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CollaborationIndicatorWidget extends StatelessWidget {
  final List<Map<String, dynamic>> activeUsers;
  final bool isTyping;
  final String? typingUser;

  const CollaborationIndicatorWidget({
    Key? key,
    required this.activeUsers,
    this.isTyping = false,
    this.typingUser,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active users avatars
          if (activeUsers.isNotEmpty)
            Row(
              children: [
                Text(
                  'Collaborators:',
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: activeUsers.map((user) {
                        return Container(
                          margin: EdgeInsets.only(right: 1.w),
                          child: Tooltip(
                            message: user['name'] as String,
                            child: CircleAvatar(
                              radius: 2.5.w,
                              backgroundColor: Color(user['color'] as int),
                              child: Text(
                                (user['name'] as String)
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style: AppTheme.lightTheme.textTheme.labelSmall
                                    ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),

          // Typing indicator
          if (isTyping && typingUser != null)
            Container(
              margin: EdgeInsets.only(top: 0.5.h),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'edit',
                    color: AppTheme.primaryLight,
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    '$typingUser is typing...',
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.primaryLight,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  SizedBox(
                    width: 4.w,
                    height: 4.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryLight),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
