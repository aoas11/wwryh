import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/hello_kitty_decorative_widget.dart';

class ColumnPreviewWidget extends StatelessWidget {
  final String columnName;
  final String columnType;
  final String iconName;
  final bool isVisible;

  const ColumnPreviewWidget({
    Key? key,
    required this.columnName,
    required this.columnType,
    required this.iconName,
    required this.isVisible,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.lightTheme.colorScheme.surface,
            AppTheme.lightTheme.colorScheme.primaryContainer
                .withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.4),
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.15),
            blurRadius: 12.0,
            offset: Offset(0, 4),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Kawaii decorative elements
          Positioned(
            top: 0,
            right: 2.w,
            child: Row(
              children: [
                Text(
                  '🎀',
                  style: TextStyle(fontSize: 16),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .rotate(
                      begin: 0,
                      end: 0.1,
                      duration: 2000.ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .rotate(
                      begin: 0.1,
                      end: -0.1,
                      duration: 2000.ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .rotate(
                      begin: -0.1,
                      end: 0,
                      duration: 2000.ms,
                      curve: Curves.easeInOut,
                    ),
                SizedBox(width: 1.w),
                Text(
                  '✨',
                  style: TextStyle(fontSize: 14),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .scale(
                      begin: Offset(1.0, 1.0),
                      end: Offset(1.2, 1.2),
                      duration: 1500.ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .scale(
                      begin: Offset(1.2, 1.2),
                      end: Offset(1.0, 1.0),
                      duration: 1500.ms,
                      curve: Curves.easeInOut,
                    ),
              ],
            ),
          ),

          // Hello Kitty decorative element
          Positioned(
            bottom: 0,
            left: 0,
            child: HelloKittyDecorativeWidget(
              size: 6.w,
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.3),
              animate: true,
            ),
          ),

          // Main content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Animated icon container
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.2),
                          AppTheme.lightTheme.colorScheme.primaryContainer
                              .withValues(alpha: 0.15),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                    child: CustomIconWidget(
                      iconName: iconName,
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 5.w,
                    ),
                  ).animate(onPlay: (c) => c.repeat()).shimmer(
                        delay: 2000.ms,
                        duration: 1000.ms,
                        color: Colors.white.withValues(alpha: 0.3),
                      ),

                  SizedBox(width: 3.w),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Preview label with cute styling
                        Row(
                          children: [
                            Text(
                              'Column Preview',
                              style: AppTheme.lightTheme.textTheme.labelMedium
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              '♡',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.lightTheme.colorScheme.primary
                                    .withValues(alpha: 0.6),
                              ),
                            )
                                .animate(onPlay: (c) => c.repeat())
                                .scale(
                                  begin: Offset(1.0, 1.0),
                                  end: Offset(1.3, 1.3),
                                  duration: 1800.ms,
                                  curve: Curves.easeInOut,
                                )
                                .then()
                                .scale(
                                  begin: Offset(1.3, 1.3),
                                  end: Offset(1.0, 1.0),
                                  duration: 1800.ms,
                                  curve: Curves.easeInOut,
                                ),
                          ],
                        ),

                        SizedBox(height: 0.5.h),

                        // Column name with enhanced styling
                        Text(
                          columnName.isEmpty
                              ? 'Untitled Column ✨'
                              : '$columnName 💫',
                          style: AppTheme.lightTheme.textTheme.titleMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.lightTheme.colorScheme.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Enhanced visibility indicator
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isVisible
                            ? [
                                AppTheme.lightTheme.colorScheme.tertiary
                                    .withValues(alpha: 0.3),
                                AppTheme.lightTheme.colorScheme.tertiary
                                    .withValues(alpha: 0.15),
                              ]
                            : [
                                AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.15),
                                AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.08),
                              ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(25.0),
                      border: Border.all(
                        color: isVisible
                            ? AppTheme.lightTheme.colorScheme.tertiary
                                .withValues(alpha: 0.4)
                            : AppTheme.lightTheme.colorScheme.onSurface
                                .withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: isVisible ? 'visibility' : 'visibility_off',
                          color: isVisible
                              ? AppTheme.lightTheme.colorScheme.tertiary
                              : AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          isVisible ? 'Visible ✓' : 'Hidden ✗',
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: isVisible
                                ? AppTheme.lightTheme.colorScheme.tertiary
                                : AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ).animate(target: isVisible ? 1 : 0).scale(
                        begin: Offset(1.0, 1.0),
                        end: Offset(1.05, 1.05),
                        duration: 200.ms,
                      ),
                ],
              ),

              SizedBox(height: 2.h),

              // Enhanced type indicator
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.lightTheme.colorScheme.primaryContainer
                          .withValues(alpha: 0.4),
                      AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.1),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Type: ',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$columnType 🎯',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: -0.1, end: 0, duration: 600.ms, curve: Curves.easeOut);
  }
}
