import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FormulaBarWidget extends StatefulWidget {
  final String? currentFormula;
  final Function(String) onFormulaChanged;
  final VoidCallback onApply;
  final VoidCallback onCancel;

  const FormulaBarWidget({
    Key? key,
    this.currentFormula,
    required this.onFormulaChanged,
    required this.onApply,
    required this.onCancel,
  }) : super(key: key);

  @override
  State<FormulaBarWidget> createState() => _FormulaBarWidgetState();
}

class _FormulaBarWidgetState extends State<FormulaBarWidget> {
  late TextEditingController _controller;
  final List<String> _formulaOptions = [
    'SUM',
    'AVERAGE',
    'COUNT',
    'MAX',
    'MIN'
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentFormula ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insertFormula(String formula) {
    final currentText = _controller.text;
    final selection = _controller.selection;
    final newText = currentText.replaceRange(
      selection.start,
      selection.end,
      '=$formula()',
    );
    _controller.text = newText;
    _controller.selection = TextSelection.collapsed(
      offset: newText.length - 1,
    );
    widget.onFormulaChanged(newText);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: AppTheme.borderLight,
            width: 1.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 4.0,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Formula input field
          Container(
            padding: EdgeInsets.all(3.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: CustomIconWidget(
                    iconName: 'functions',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: widget.onFormulaChanged,
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Enter formula (e.g., =SUM(A1:A10))',
                      hintStyle:
                          AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondaryLight,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: AppTheme.borderLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          width: 2.0,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 1.5.h,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Row(
                  children: [
                    GestureDetector(
                      onTap: widget.onApply,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: CustomIconWidget(
                          iconName: 'check',
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          size: 5.w,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    GestureDetector(
                      onTap: widget.onCancel,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: AppTheme.errorLight,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: CustomIconWidget(
                          iconName: 'close',
                          color: AppTheme.lightTheme.colorScheme.onError,
                          size: 5.w,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Formula shortcuts
          Container(
            height: 6.h,
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _formulaOptions.length,
              separatorBuilder: (context, index) => SizedBox(width: 2.w),
              itemBuilder: (context, index) {
                final formula = _formulaOptions[index];
                return GestureDetector(
                  onTap: () => _insertFormula(formula),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        formula,
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
