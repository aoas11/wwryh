import 'package:flutter/material.dart';
import 'dart:math';

class KawaiiFloatingHeartsWidget extends StatefulWidget {
  final int heartCount;
  final Duration animationDuration;

  const KawaiiFloatingHeartsWidget({
    Key? key,
    this.heartCount = 5,
    this.animationDuration = const Duration(seconds: 3),
  }) : super(key: key);

  @override
  State<KawaiiFloatingHeartsWidget> createState() =>
      _KawaiiFloatingHeartsWidgetState();
}

class _KawaiiFloatingHeartsWidgetState extends State<KawaiiFloatingHeartsWidget>
    with TickerProviderStateMixin {
  List<AnimationController> _controllers = [];
  List<Animation<double>> _moveAnimations = [];
  List<Animation<double>> _fadeAnimations = [];
  List<Animation<double>> _scaleAnimations = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    final random = Random();

    for (int i = 0; i < widget.heartCount; i++) {
      final controller = AnimationController(
        duration: widget.animationDuration,
        vsync: this,
      );

      final moveAnimation = Tween<double>(
        begin: 0.0,
        end: -100.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
      ));

      final fadeAnimation = Tween<double>(
        begin: 1.0,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ));

      final scaleAnimation = Tween<double>(
        begin: 1.0,
        end: 0.5,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ));

      _controllers.add(controller);
      _moveAnimations.add(moveAnimation);
      _fadeAnimations.add(fadeAnimation);
      _scaleAnimations.add(scaleAnimation);

      // Start animation with random delay
      Future.delayed(Duration(milliseconds: random.nextInt(2000)), () {
        if (mounted) {
          controller.repeat();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 100,
      child: Stack(
        children: List.generate(widget.heartCount, (index) {
          final random = Random(index);
          final colors = [
            Colors.pink.shade200,
            Colors.red.shade200,
            Colors.purple.shade200,
            Colors.pinkAccent.shade200,
          ];

          return AnimatedBuilder(
            animation: _controllers[index],
            builder: (context, child) {
              return Positioned(
                left: random.nextDouble() * 300,
                bottom: _moveAnimations[index].value,
                child: Opacity(
                  opacity: _fadeAnimations[index].value,
                  child: Transform.scale(
                    scale: _scaleAnimations[index].value,
                    child: Icon(
                      Icons.favorite,
                      color: colors[random.nextInt(colors.length)],
                      size: 16 + random.nextDouble() * 8,
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
