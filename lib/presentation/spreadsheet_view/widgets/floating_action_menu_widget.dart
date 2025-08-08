import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FloatingActionMenuWidget extends StatefulWidget {
  final VoidCallback onAddRow;
  final VoidCallback onAddColumn;
  final VoidCallback onFormulaHelper;

  const FloatingActionMenuWidget({
    Key? key,
    required this.onAddRow,
    required this.onAddColumn,
    required this.onFormulaHelper,
  }) : super(key: key);

  @override
  State<FloatingActionMenuWidget> createState() =>
      _FloatingActionMenuWidgetState();
}

class _FloatingActionMenuWidgetState extends State<FloatingActionMenuWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // Backdrop
        if (_isExpanded)
          GestureDetector(
            onTap: _toggleMenu,
            child: Container(
              width: 100.w,
              height: 100.h,
              color: Colors.black.withValues(alpha: 0.3),
            ),
          ),
        // Menu items
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Opacity(
                    opacity: _animation.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildMenuItem(
                          icon: 'functions',
                          label: 'Formula Helper',
                          onTap: () {
                            widget.onFormulaHelper();
                            _toggleMenu();
                          },
                        ),
                        SizedBox(height: 2.h),
                        _buildMenuItem(
                          icon: 'view_column',
                          label: 'Add Column',
                          onTap: () {
                            widget.onAddColumn();
                            _toggleMenu();
                          },
                        ),
                        SizedBox(height: 2.h),
                        _buildMenuItem(
                          icon: 'add',
                          label: 'Add Row',
                          onTap: () {
                            widget.onAddRow();
                            _toggleMenu();
                          },
                        ),
                        SizedBox(height: 2.h),
                      ],
                    ),
                  ),
                );
              },
            ),
            // Main FAB
            FloatingActionButton(
              onPressed: _toggleMenu,
              backgroundColor: AppTheme.lightTheme.colorScheme.primary,
              child: AnimatedRotation(
                turns: _isExpanded ? 0.125 : 0.0,
                duration: Duration(milliseconds: 300),
                child: CustomIconWidget(
                  iconName: _isExpanded ? 'close' : 'add',
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                  size: 7.w,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: AppTheme.shadowLight,
                blurRadius: 4.0,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
              color: AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.shadowLight,
                  blurRadius: 4.0,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: icon,
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
