import 'package:flutter/material.dart';

import '../theme/clarion_theme.dart';

class ClarionMark extends StatelessWidget {
  const ClarionMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MarkPainter()),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = ClarionColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = ClarionColors.accent;

    final bell = Path()
      ..moveTo(size.width * 0.30, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.12,
        size.width * 0.46,
        size.height * 0.12,
      )
      ..lineTo(size.width * 0.54, size.height * 0.12)
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.12,
        size.width * 0.70,
        size.height * 0.28,
      )
      ..lineTo(size.width * 0.76, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.74,
        size.width * 0.24,
        size.height * 0.62,
      )
      ..close();
    canvas.drawPath(bell, fill);

    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.80),
      size.width * 0.05,
      fill,
    );

    for (var i = 0; i < 3; i++) {
      final rect = Rect.fromCenter(
        center: Offset(size.width * 0.78, size.height * 0.42),
        width: size.width * (0.22 + i * 0.22),
        height: size.height * (0.28 + i * 0.22),
      );
      canvas.drawArc(rect, -0.9, 1.8, false, gold);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
