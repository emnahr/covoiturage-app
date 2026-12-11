import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppLogoMark extends StatelessWidget {
  const AppLogoMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _LogoMarkPainter()),
  );
}

class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 40;
    canvas.save();
    canvas.scale(scale);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 40, 40),
        const Radius.circular(12),
      ),
      Paint()..color = AppColors.primary,
    );

    final path = Path()
      ..moveTo(11, 28)
      ..cubicTo(11, 19, 29, 21, 29, 12);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.sun
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    final dot = Paint()..color = AppColors.primaryForeground;
    canvas
      ..drawCircle(const Offset(11, 28), 3.5, dot)
      ..drawCircle(const Offset(29, 12), 3.5, dot)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) => false;
}
