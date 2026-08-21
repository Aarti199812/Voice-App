import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/clarion_theme.dart';

/// Overlapping 3D sine ribbons used on the listening / recorder screen.
class ListeningWaves extends StatefulWidget {
  const ListeningWaves({
    super.key,
    this.active = true,
    this.intensity = 0.55,
  });

  final bool active;
  final double intensity;

  @override
  State<ListeningWaves> createState() => _ListeningWavesState();
}

class _ListeningWavesState extends State<ListeningWaves>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tick;

  @override
  void initState() {
    super.initState();
    _tick = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tick,
      builder: (context, _) {
        return CustomPaint(
          painter: _WavePainter(
            time: _tick.value * math.pi * 2,
            active: widget.active,
            intensity: widget.intensity.clamp(0.12, 1.0),
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _Ribbon {
  const _Ribbon({
    required this.freq,
    required this.phase,
    required this.amp,
    required this.thickness,
    required this.speed,
    required this.colors,
  });

  final double freq;
  final double phase;
  final double amp;
  final double thickness;
  final double speed;
  final List<Color> colors;
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.time,
    required this.active,
    required this.intensity,
  });

  final double time;
  final bool active;
  final double intensity;

  static const _ribbons = [
    _Ribbon(
      freq: 0.018,
      phase: 0.35,
      amp: 78,
      thickness: 22,
      speed: 1.15,
      colors: [Color(0xFFD4CBFF), Color(0xFF7B6CFF), Color(0xFF2C2478)],
    ),
    _Ribbon(
      freq: 0.0155,
      phase: 2.4,
      amp: 64,
      thickness: 18,
      speed: 0.92,
      colors: [Color(0xFFB9AEFF), Color(0xFF5C4EE8), Color(0xFF1C1658)],
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time;
    final breathe = active
        ? 0.72 + intensity * 0.55 + math.sin(t * 1.6) * 0.08
        : 0.38 + math.sin(t * 0.8) * 0.06;

    for (final ribbon in _ribbons) {
      _drawRibbon(canvas, size, ribbon, t * ribbon.speed, breathe);
    }
  }

  void _drawRibbon(
    Canvas canvas,
    Size size,
    _Ribbon ribbon,
    double t,
    double breathe,
  ) {
    final cx = size.width / 2;
    final cy = size.height * 0.52;
    const steps = 96;
    final top = <Offset>[];
    final bot = <Offset>[];

    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final nx = (x - cx) / (size.width * 0.46);
      final env = math.exp(-nx * nx * 2.15);
      final theta = x * ribbon.freq + t + ribbon.phase;
      final y = cy + math.sin(theta) * ribbon.amp * breathe * env;
      final slope = math.cos(theta) * ribbon.amp * ribbon.freq * breathe * env;
      final ang = math.atan(slope);
      final thick = ribbon.thickness * env * (0.55 + breathe * 0.45);
      top.add(Offset(x + math.sin(ang) * thick, y - math.cos(ang) * thick));
      bot.add(Offset(x - math.sin(ang) * thick, y + math.cos(ang) * thick));
    }

    final path = Path()..moveTo(top.first.dx, top.first.dy);
    for (final p in top.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in bot.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();

    canvas.save();
    canvas.translate(0, 10);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x66050A18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..color = ClarionColors.waveMid.withOpacity(0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );

    final bounds = path.getBounds();
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(bounds.center.dx, bounds.top),
          Offset(bounds.center.dx, bounds.bottom),
          ribbon.colors,
          const [0.0, 0.48, 1.0],
        ),
    );

    final highlight = Path()..moveTo(top.first.dx, top.first.dy);
    for (final p in top.skip(1)) {
      highlight.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      highlight,
      Paint()
        ..color = Colors.white.withOpacity(0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.active != active ||
        oldDelegate.intensity != intensity;
  }
}
