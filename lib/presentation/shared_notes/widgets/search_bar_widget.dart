import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SearchBarWidget extends StatefulWidget {
  final String searchQuery;
  final Function(String) onSearchChanged;
  final VoidCallback? onFilterTap;

  const SearchBarWidget({
    Key? key,
    required this.searchQuery,
    required this.onSearchChanged,
    this.onFilterTap,
  }) : super(key: key);

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget>
    with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isSearchActive = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: _isSearchActive
                            ? AppTheme.primaryLight
                            : AppTheme.borderLight,
                        width: _isSearchActive ? 2 : 1,
                      ),
                      boxShadow: _isSearchActive
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryLight
                                    .withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: AppTheme.shadowLight,
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                    ),
                    child: TextField(
                      controller: _controller,
                      onChanged: widget.onSearchChanged,
                      onTap: () {
                        setState(() => _isSearchActive = true);
                        _animationController.forward();
                      },
                      onSubmitted: (value) {
                        setState(() => _isSearchActive = false);
                        _animationController.reverse();
                      },
                      onEditingComplete: () {
                        setState(() => _isSearchActive = false);
                        _animationController.reverse();
                      },
                      decoration: InputDecoration(
                        hintText: 'Search notes...',
                        hintStyle:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryLight,
                        ),
                        prefixIcon: Container(
                          padding: EdgeInsets.all(3.w),
                          child: CustomIconWidget(
                            iconName: 'search',
                            color: _isSearchActive
                                ? AppTheme.primaryLight
                                : AppTheme.textSecondaryLight,
                            size: 20,
                          ),
                        ),
                        suffixIcon: _controller.text.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  _controller.clear();
                                  widget.onSearchChanged('');
                                  setState(() => _isSearchActive = false);
                                  _animationController.reverse();
                                },
                                child: Container(
                                  padding: EdgeInsets.all(3.w),
                                  child: CustomIconWidget(
                                    iconName: 'clear',
                                    color: AppTheme.textSecondaryLight,
                                    size: 18,
                                  ),
                                ),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 2.h,
                        ),
                      ),
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimaryLight,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.onFilterTap != null) ...[
            SizedBox(width: 3.w),
            GestureDetector(
              onTap: widget.onFilterTap,
              child: Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.borderLight,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.shadowLight,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: CustomIconWidget(
                  iconName: 'tune',
                  color: AppTheme.primaryLight,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
