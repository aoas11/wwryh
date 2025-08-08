import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/hello_kitty_decorative_widget.dart';

class ColumnTypeCard extends StatelessWidget {
  final String type;
  final String title;
  final String iconName;
  final bool isSelected;
  final VoidCallback onTap;

  const ColumnTypeCard({
    Key? key,
    required this.type,
    required this.title,
    required this.iconName,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 25.w,
        height: 12.h,
        margin: EdgeInsets.only(right: 3.w),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.15),
                    AppTheme.lightTheme.colorScheme.primaryContainer
                        .withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isSelected ? AppTheme.lightTheme.colorScheme.surface : null,
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: isSelected ? 2.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.3),
                    blurRadius: 12.0,
                    offset: Offset(0, 4),
                    spreadRadius: 1,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6.0,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Stack(
          children: [
            // Kawaii sparkle effect for selected cards
            if (isSelected)
              Positioned(
                top: 1.h,
                right: 2.w,
                child: Text(
                  '✨',
                  style: TextStyle(fontSize: 12),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .scale(
                      begin: Offset(1.0, 1.0),
                      end: Offset(1.3, 1.3),
                      duration: 1000.ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .scale(
                      begin: Offset(1.3, 1.3),
                      end: Offset(1.0, 1.0),
                      duration: 1000.ms,
                      curve: Curves.easeInOut,
                    ),
              ),

            // Hello Kitty face for special types
            if (isSelected && (type == 'text' || type == 'yesno'))
              Positioned(
                bottom: 1.h,
                left: 1.w,
                child: HelloKittyDecorativeWidget(
                  size: 4.w,
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.3),
                  animate: true,
                ),
              ),

            // Main content
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon with bounce animation when selected
                AnimatedScale(
                  scale: isSelected ? 1.1 : 1.0,
                  duration: Duration(milliseconds: 200),
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: CustomIconWidget(
                      iconName: iconName,
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                      size: isSelected ? 6.5.w : 6.w,
                    ),
                  ),
                ),

                SizedBox(height: 1.h),

                // Title with cute styling
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: isSelected ? 11.sp : 10.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ).animate(target: isSelected ? 1 : 0).scale(
            begin: Offset(1.0, 1.0),
            end: Offset(1.05, 1.05),
            duration: 200.ms,
            curve: Curves.easeInOut,
          ),
    );
  }
}
