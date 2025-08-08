import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../core/app_export.dart';
import '../theme/app_theme.dart';
import './hello_kitty_decorative_widget.dart';
import './kawaii_floating_hearts_widget.dart';

class KawaiiSuccessWidget extends StatefulWidget {
  final String message;
  final VoidCallback? onDismiss;

  const KawaiiSuccessWidget({
    Key? key,
    required this.message,
    this.onDismiss,
  }) : super(key: key);

  @override
  State<KawaiiSuccessWidget> createState() => _KawaiiSuccessWidgetState();
}

class _KawaiiSuccessWidgetState extends State<KawaiiSuccessWidget>
    with TickerProviderStateMixin {
  late AnimationController _containerController;
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _buttonController;
  late AnimationController _shimmerController;

  late Animation<double> _containerScaleAnimation;
  late Animation<double> _containerFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _textSlideAnimation;
  late Animation<double> _buttonFadeAnimation;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
  }

  void _initializeAnimations() {
    // Container animations
    _containerController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _containerScaleAnimation = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _containerController,
      curve: Curves.easeOut,
    ));
    _containerFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _containerController,
      curve: Curves.easeIn,
    ));

    // Logo animations
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));
    _logoFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeIn,
    ));

    // Text animations
    _textController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _textFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeIn,
    ));
    _textSlideAnimation = Tween<double>(
      begin: 0.3,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOut,
    ));

    // Button animations
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _buttonFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _buttonController,
      curve: Curves.easeIn,
    ));
    _buttonScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _buttonController,
      curve: Curves.easeOut,
    ));

    // Shimmer animation
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAnimations() {
    _containerController.forward();

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _logoController.forward();
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _textController.forward();
    });

    if (widget.onDismiss != null) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _buttonController.forward();
      });
    }

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _shimmerController.repeat();
    });
  }

  @override
  void dispose() {
    _containerController.dispose();
    _logoController.dispose();
    _textController.dispose();
    _buttonController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _containerController,
        _logoController,
        _textController,
        _buttonController,
        _shimmerController,
      ]),
      builder: (context, child) {
        return Opacity(
          opacity: _containerFadeAnimation.value,
          child: Transform.scale(
            scale: _containerScaleAnimation.value,
            child: Container(
              padding: EdgeInsets.all(4.w),
              margin: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.lightTheme.colorScheme.tertiary
                        .withValues(alpha: 0.1),
                    AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.3),
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.2),
                    blurRadius: 12.0,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Floating hearts in background
                  Positioned.fill(
                    child: KawaiiFloatingHeartsWidget(),
                  ),

                  // Main content
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Hello Kitty face with bounce animation
                      Opacity(
                        opacity: _logoFadeAnimation.value,
                        child: Transform.scale(
                          scale: _logoScaleAnimation.value,
                          child: HelloKittyDecorativeWidget(
                            size: 12.w,
                            animate: false, // Disable internal animation
                          ),
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // Success message with shimmer effect
                      Opacity(
                        opacity: _textFadeAnimation.value,
                        child: Transform.translate(
                          offset: Offset(0, _textSlideAnimation.value * 20),
                          child: Stack(
                            children: [
                              Text(
                                widget.message,
                                textAlign: TextAlign.center,
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              // Shimmer overlay
                              ClipRect(
                                child: Container(
                                  width: double.infinity,
                                  child: Transform.translate(
                                    offset: Offset(
                                        _shimmerAnimation.value * 200, 0),
                                    child: Container(
                                      width: 50,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            Colors.white.withValues(alpha: 0.6),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (widget.onDismiss != null) ...[
                        SizedBox(height: 2.h),

                        // Cute dismiss button
                        Opacity(
                          opacity: _buttonFadeAnimation.value,
                          child: Transform.scale(
                            scale: _buttonScaleAnimation.value,
                            child: ElevatedButton(
                              onPressed: widget.onDismiss,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppTheme.lightTheme.colorScheme.primary,
                                foregroundColor:
                                    AppTheme.lightTheme.colorScheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25.0),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Kawaii! ✨',
                                    style: AppTheme
                                        .lightTheme.textTheme.labelLarge
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.onPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
