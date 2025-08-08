import 'package:flutter/material.dart';

import '../core/app_export.dart';
import '../theme/app_theme.dart';

class HelloKittyDecorativeWidget extends StatefulWidget {
  final double size;
  final Color? color;
  final bool animate;

  const HelloKittyDecorativeWidget({
    Key? key,
    this.size = 24.0,
    this.color,
    this.animate = true,
  }) : super(key: key);

  @override
  State<HelloKittyDecorativeWidget> createState() =>
      _HelloKittyDecorativeWidgetState();
}

class _HelloKittyDecorativeWidgetState extends State<HelloKittyDecorativeWidget>
    with SingleTickerProviderStateMixin {
  AnimationController? _animationController;
  Animation<double>? _scaleAnimation;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _initializeAnimation();
    }
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOut,
    ));

    // Create breathing effect
    _animationController!.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animationController!.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _animationController!.forward();
      }
    });

    _animationController!.forward();
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kittyColor = widget.color ?? AppTheme.lightTheme.colorScheme.primary;

    Widget kittyFace = Container(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: HelloKittyFacePainter(color: kittyColor),
      ),
    );

    if (widget.animate && _scaleAnimation != null) {
      return AnimatedBuilder(
        animation: _scaleAnimation!,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation!.value,
            child: kittyFace,
          );
        },
      );
    }

    return kittyFace;
  }
}

class HelloKittyFacePainter extends CustomPainter {
  final Color color;

  HelloKittyFacePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final Paint bowPaint = Paint()
      ..color = Colors.red.shade300
      ..style = PaintingStyle.fill;

    final Paint eyePaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.fill;

    final Paint nosePaint = Paint()
      ..color = Colors.yellow.shade700
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Main face (white/pink circle)
    canvas.drawCircle(center, radius, paint);

    // Ears
    canvas.drawCircle(
      Offset(center.dx - radius * 0.6, center.dy - radius * 0.6),
      radius * 0.3,
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.6, center.dy - radius * 0.6),
      radius * 0.3,
      paint,
    );

    // Bow on left ear
    final bowPath = Path();
    final bowCenter =
        Offset(center.dx - radius * 0.6, center.dy - radius * 0.6);
    bowPath.moveTo(bowCenter.dx - radius * 0.15, bowCenter.dy);
    bowPath.quadraticBezierTo(
      bowCenter.dx,
      bowCenter.dy - radius * 0.1,
      bowCenter.dx + radius * 0.15,
      bowCenter.dy,
    );
    bowPath.quadraticBezierTo(
      bowCenter.dx,
      bowCenter.dy + radius * 0.1,
      bowCenter.dx - radius * 0.15,
      bowCenter.dy,
    );
    canvas.drawPath(bowPath, bowPaint);

    // Eyes (simple dots)
    canvas.drawCircle(
      Offset(center.dx - radius * 0.25, center.dy - radius * 0.15),
      radius * 0.08,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.25, center.dy - radius * 0.15),
      radius * 0.08,
      eyePaint,
    );

    // Nose (tiny yellow oval)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.05),
        width: radius * 0.12,
        height: radius * 0.08,
      ),
      nosePaint,
    );

    // Whiskers
    final whiskerPaint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Left whiskers
    canvas.drawLine(
      Offset(center.dx - radius * 0.7, center.dy),
      Offset(center.dx - radius * 0.4, center.dy - radius * 0.1),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius * 0.7, center.dy + radius * 0.15),
      Offset(center.dx - radius * 0.4, center.dy + radius * 0.05),
      whiskerPaint,
    );

    // Right whiskers
    canvas.drawLine(
      Offset(center.dx + radius * 0.4, center.dy - radius * 0.1),
      Offset(center.dx + radius * 0.7, center.dy),
      whiskerPaint,
    );
    canvas.drawLine(
      Offset(center.dx + radius * 0.4, center.dy + radius * 0.05),
      Offset(center.dx + radius * 0.7, center.dy + radius * 0.15),
      whiskerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
