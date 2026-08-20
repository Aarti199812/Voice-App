import 'package:flutter/material.dart';

import '../theme/clarion_theme.dart';

class WaveformView extends StatelessWidget {
  const WaveformView({
    super.key,
    required this.samples,
    this.progress = 0,
    this.height = 56,
    this.color,
    this.playedColor,
    this.onSeek,
  });

  final List<double> samples;
  final double progress;
  final double height;
  final Color? color;
  final Color? playedColor;
  final ValueChanged<double>? onSeek;

  @override
  Widget build(BuildContext context) {
    final bars = samples.isEmpty ? List<double>.filled(28, 0.08) : samples;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: onSeek == null
          ? null
          : (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              onSeek!((details.localPosition.dx / box.size.width).clamp(0.0, 1.0));
            },
      onHorizontalDragUpdate: onSeek == null
          ? null
          : (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              onSeek!((details.localPosition.dx / box.size.width).clamp(0.0, 1.0));
            },
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: WaveformPainter(
            samples: bars,
            progress: progress,
            color: color ?? ClarionColors.shadow,
            playedColor: playedColor ?? ClarionColors.accent,
          ),
        ),
      ),
    );
  }
}

class WaveformPainter extends CustomPainter {
  WaveformPainter({
    required this.samples,
    required this.progress,
    required this.color,
    required this.playedColor,
  });

  final List<double> samples;
  final double progress;
  final Color color;
  final Color playedColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;
    final barSlot = size.width / samples.length;
    final gap = (barSlot * 0.38).clamp(1.0, 2.4);
    final barWidth = (barSlot - gap).clamp(1.2, 6.0);
    final radius = Radius.circular(barWidth);

    for (var i = 0; i < samples.length; i++) {
      final amplitude = samples[i].clamp(0.08, 1.0);
      final barHeight = amplitude * size.height;
      final x = i * barSlot + (barSlot - barWidth) / 2;
      final y = (size.height - barHeight) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        radius,
      );
      final played = (i + 0.5) / samples.length <= progress;
      canvas.drawRRect(
        rect,
        Paint()..color = played ? playedColor : color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.samples != samples ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.playedColor != playedColor;
  }
}
