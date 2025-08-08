import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ColumnHeaderWidget extends StatelessWidget {
  final List<Map<String, dynamic>> columns;
  final ScrollController scrollController;

  const ColumnHeaderWidget({
    Key? key,
    required this.columns,
    required this.scrollController,
  }) : super(key: key);

  String _getColumnIcon(String type) {
    switch (type.toLowerCase()) {
      case 'text':
        return 'text_fields';
      case 'number':
        return 'calculate';
      case 'yes/no':
        return 'favorite';
      case 'phone':
        return 'phone';
      case 'currency':
        return 'attach_money';
      case 'dropdown':
        return 'arrow_drop_down';
      case 'url':
        return 'link';
      case 'status':
        return 'flag';
      case 'formula':
        return 'functions';
      case 'photo':
        return 'photo_camera';
      default:
        return 'text_fields';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 7.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.borderLight,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          // Row number header
          Container(
            width: 12.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer,
              border: Border(
                right: BorderSide(
                  color: AppTheme.borderLight,
                  width: 1.0,
                ),
              ),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'grid_on',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
            ),
          ),
          // Scrollable column headers
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...columns.asMap().entries.map((entry) {
                    final index = entry.key;
                    final column = entry.value;
                    return Container(
                      width: 25.w,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.surface,
                        border: Border(
                          right: BorderSide(
                            color: AppTheme.borderLight,
                            width: 1.0,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 1.h),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomIconWidget(
                                  iconName: _getColumnIcon(
                                      column['columnType'] as String),
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  size: 4.w,
                                ),
                                SizedBox(width: 1.w),
                                Expanded(
                                  child: Text(
                                    column['name'] as String,
                                    style: AppTheme
                                        .lightTheme.textTheme.labelMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimaryLight,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if ((column['columnType'] as String)
                                    .toLowerCase() ==
                                'currency')
                              Text(
                                column['symbol'] as String? ?? '\$',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: AppTheme.textSecondaryLight,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  // Sum column header
                  Container(
                    width: 20.w,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primaryContainer,
                      border: Border(
                        right: BorderSide(
                          color: AppTheme.borderLight,
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'monetization_on',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 4.w,
                          ),
                          Text(
                            'Sum',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
