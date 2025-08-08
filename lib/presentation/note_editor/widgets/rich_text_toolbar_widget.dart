import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RichTextToolbarWidget extends StatelessWidget {
  final bool isBold;
  final bool isItalic;
  final bool isBulletList;
  final bool isNumberedList;
  final Color selectedColor;
  final VoidCallback onBoldPressed;
  final VoidCallback onItalicPressed;
  final VoidCallback onBulletListPressed;
  final VoidCallback onNumberedListPressed;
  final Function(Color) onColorSelected;
  final VoidCallback onUndoPressed;
  final VoidCallback onRedoPressed;

  const RichTextToolbarWidget({
    Key? key,
    required this.isBold,
    required this.isItalic,
    required this.isBulletList,
    required this.isNumberedList,
    required this.selectedColor,
    required this.onBoldPressed,
    required this.onItalicPressed,
    required this.onBulletListPressed,
    required this.onNumberedListPressed,
    required this.onColorSelected,
    required this.onUndoPressed,
    required this.onRedoPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: AppTheme.borderLight,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        child: Row(
          children: [
            // Bold button with Hello Kitty bow
            _buildToolbarButton(
              icon: 'format_bold',
              isActive: isBold,
              onPressed: onBoldPressed,
              tooltip: 'Bold',
            ),
            SizedBox(width: 2.w),

            // Italic button with ribbon
            _buildToolbarButton(
              icon: 'format_italic',
              isActive: isItalic,
              onPressed: onItalicPressed,
              tooltip: 'Italic',
            ),
            SizedBox(width: 2.w),

            // Bullet list with Hello Kitty dots
            _buildToolbarButton(
              icon: 'format_list_bulleted',
              isActive: isBulletList,
              onPressed: onBulletListPressed,
              tooltip: 'Bullet List',
            ),
            SizedBox(width: 2.w),

            // Numbered list
            _buildToolbarButton(
              icon: 'format_list_numbered',
              isActive: isNumberedList,
              onPressed: onNumberedListPressed,
              tooltip: 'Numbered List',
            ),
            SizedBox(width: 2.w),

            // Color picker
            _buildColorPicker(),
            SizedBox(width: 2.w),

            // Undo
            _buildToolbarButton(
              icon: 'undo',
              isActive: false,
              onPressed: onUndoPressed,
              tooltip: 'Undo',
            ),
            SizedBox(width: 2.w),

            // Redo
            _buildToolbarButton(
              icon: 'redo',
              isActive: false,
              onPressed: onRedoPressed,
              tooltip: 'Redo',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbarButton({
    required String icon,
    required bool isActive,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 10.w,
          height: 5.h,
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.primaryLight.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isActive
                ? Border.all(color: AppTheme.primaryLight, width: 1)
                : null,
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: icon,
              color: isActive
                  ? AppTheme.primaryLight
                  : AppTheme.lightTheme.colorScheme.onSurface,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    final List<Color> colors = [
      Colors.black,
      AppTheme.primaryLight,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    return PopupMenuButton<Color>(
      onSelected: onColorSelected,
      tooltip: 'Text Color',
      child: Container(
        width: 10.w,
        height: 5.h,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomIconWidget(
                iconName: 'format_color_text',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 18,
              ),
              Container(
                width: 6.w,
                height: 0.3.h,
                decoration: BoxDecoration(
                  color: selectedColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
      itemBuilder: (context) => colors.map((color) {
        return PopupMenuItem<Color>(
          value: color,
          child: Row(
            children: [
              Container(
                width: 6.w,
                height: 3.h,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.borderLight),
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                _getColorName(color),
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _getColorName(Color color) {
    if (color == Colors.black) return 'Black';
    if (color == AppTheme.primaryLight) return 'Pink';
    if (color == Colors.red) return 'Red';
    if (color == Colors.blue) return 'Blue';
    if (color == Colors.green) return 'Green';
    if (color == Colors.orange) return 'Orange';
    if (color == Colors.purple) return 'Purple';
    if (color == Colors.teal) return 'Teal';
    return 'Color';
  }
}
