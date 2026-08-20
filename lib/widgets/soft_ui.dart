import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/clarion_theme.dart';

class SoftShadows {
  static List<BoxShadow> raised({double dip = 1, Color? tint}) {
    final dark = tint ?? ClarionColors.shadow;
    return [
      BoxShadow(
        color: Colors.white.withOpacity(0.92),
        offset: Offset(-5 * dip, -5 * dip),
        blurRadius: 10 * dip,
      ),
      BoxShadow(
        color: dark.withOpacity(0.45),
        offset: Offset(6 * dip, 8 * dip),
        blurRadius: 14 * dip,
      ),
    ];
  }

  static List<BoxShadow> onWater({double dip = 1}) {
    return [
      BoxShadow(
        color: Colors.white.withOpacity(0.78),
        offset: Offset(-4 * dip, -4 * dip),
        blurRadius: 10 * dip,
      ),
      BoxShadow(
        color: const Color(0xFF8FB6D2).withOpacity(0.45),
        offset: Offset(5 * dip, 7 * dip),
        blurRadius: 12 * dip,
      ),
    ];
  }
}

class SoftBackChip extends StatelessWidget {
  const SoftBackChip({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: ClarionColors.card,
            borderRadius: BorderRadius.circular(18),
            boxShadow: SoftShadows.raised(dip: 0.7),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: ClarionColors.ink,
          ),
        ),
      ),
    );
  }
}

class SoftCircleButton extends StatelessWidget {
  const SoftCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 58,
    this.iconSize = 22,
    this.iconColor = ClarionColors.ink,
    this.onWater = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color iconColor;
  final bool onWater;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onPressed!();
              },
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: onWater ? const Color(0xFFEAF4FB) : ClarionColors.card,
            boxShadow: onWater ? SoftShadows.onWater() : SoftShadows.raised(dip: 0.75),
          ),
          child: Icon(icon, size: iconSize, color: iconColor),
        ),
      ),
    );
  }
}

class SoftPlayButton extends StatelessWidget {
  const SoftPlayButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 78,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onPressed!();
              },
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFB6E7FA),
                ClarionColors.playTop,
                ClarionColors.playBottom,
              ],
              stops: [0.0, 0.42, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: ClarionColors.playBottom.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.7),
                blurRadius: 10,
                offset: const Offset(-4, -4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: size * 0.12,
                left: size * 0.18,
                child: IgnorePointer(
                  child: Container(
                    width: size * 0.46,
                    height: size * 0.26,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      color: Colors.white.withOpacity(0.28),
                    ),
                  ),
                ),
              ),
              Icon(icon, size: size * 0.42, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class AlbumDisc extends StatefulWidget {
  const AlbumDisc({
    super.key,
    this.size = 196,
    this.spinning = false,
    this.child,
  });

  final double size;
  final bool spinning;
  final Widget? child;

  @override
  State<AlbumDisc> createState() => _AlbumDiscState();
}

class _AlbumDiscState extends State<AlbumDisc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (widget.spinning) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant AlbumDisc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spinning && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!widget.spinning && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = (widget.size * 0.085).clamp(4.0, 11.0);
    final inner = widget.size - ring * 2;
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8AA0B4).withOpacity(0.28),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: ClipOval(
        child: SizedBox(
          width: inner,
          height: inner,
          child: RotationTransition(
            turns: _spin,
            child: widget.child ?? const FloralCover(),
          ),
        ),
      ),
    );
  }
}

class FloralCover extends StatelessWidget {
  const FloralCover({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.1, -0.15),
          radius: 1.05,
          colors: [
            Color(0xFFEAF6FF),
            Color(0xFFC5E0F4),
            Color(0xFF9EC8E8),
          ],
        ),
      ),
      child: CustomPaint(painter: _OrchidPainter(), child: SizedBox.expand()),
    );
  }
}

class _OrchidPainter extends CustomPainter {
  const _OrchidPainter();

  void _flower(Canvas canvas, Offset c, double s, double rot, Color wash) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rot);
    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(i * math.pi * 2 / 5);
      final petal = Path()
        ..addOval(Rect.fromCenter(center: Offset(0, -s * 0.42), width: s * 0.42, height: s * 0.72));
      canvas.drawPath(petal, Paint()..color = wash);
      canvas.drawPath(
        petal,
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, s * 0.12, Paint()..color = const Color(0xFFEFE6D6));
    canvas.drawCircle(Offset(0, s * 0.02), s * 0.045, Paint()..color = const Color(0xFFD9C4A0));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bokeh = Paint()..color = const Color(0x33FFFFFF);
    canvas.drawCircle(Offset(w * 0.18, h * 0.22), 18, bokeh);
    canvas.drawCircle(Offset(w * 0.82, h * 0.18), 12, bokeh);
    canvas.drawCircle(Offset(w * 0.78, h * 0.78), 22, bokeh);

    final branch = Path()
      ..moveTo(w * 0.22, h * 0.78)
      ..quadraticBezierTo(w * 0.34, h * 0.62, w * 0.46, h * 0.5)
      ..quadraticBezierTo(w * 0.62, h * 0.34, w * 0.78, h * 0.28);
    canvas.drawPath(
      branch,
      Paint()
        ..color = const Color(0xFF5B4A5C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    _flower(canvas, Offset(w * 0.50, h * 0.46), w * 0.34, -0.2, const Color(0xDDE4F2FF));
    _flower(canvas, Offset(w * 0.68, h * 0.34), w * 0.22, 0.4, const Color(0xCCD6E4FA));
    _flower(canvas, Offset(w * 0.38, h * 0.60), w * 0.2, 0.7, const Color(0xCCE8F0FF));
    _flower(canvas, Offset(w * 0.74, h * 0.52), w * 0.18, -0.6, const Color(0xBBD0DCF5));

    final bud = Paint()..color = const Color(0xFFC9D6EA);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.30, h * 0.70), width: 10, height: 16),
      bud,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.26, h * 0.76), width: 8, height: 13),
      bud,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DripSurface extends StatelessWidget {
  const DripSurface({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: DripSurfacePainter(), child: SizedBox.expand());
  }
}

class DripSurfacePainter extends CustomPainter {
  const DripSurfacePainter();

  static Path dripPath(Size size) {
    final w = size.width;
    final y = size.height * 0.48;
    final a = size.height;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, y);

    path.cubicTo(
      w * 0.96, y + a * 0.01,
      w * 0.93, y + a * 0.095,
      w * 0.85, y + a * 0.09,
    );
    path.cubicTo(
      w * 0.78, y + a * 0.085,
      w * 0.76, y + a * 0.02,
      w * 0.69, y + a * 0.028,
    );
    path.cubicTo(
      w * 0.62, y + a * 0.036,
      w * 0.60, y + a * 0.12,
      w * 0.51, y + a * 0.11,
    );
    path.cubicTo(
      w * 0.42, y + a * 0.10,
      w * 0.41, y + a * 0.018,
      w * 0.33, y + a * 0.03,
    );
    path.cubicTo(
      w * 0.26, y + a * 0.04,
      w * 0.24, y + a * 0.125,
      w * 0.16, y + a * 0.11,
    );
    path.cubicTo(
      w * 0.09, y + a * 0.096,
      w * 0.07, y + a * 0.02,
      0, y + a * 0.03,
    );
    path.close();
    return path;
  }

  static Path dripEdge(Size size) {
    final w = size.width;
    final y = size.height * 0.48;
    final a = size.height;
    final path = Path()..moveTo(w, y);
    path.cubicTo(
      w * 0.96, y + a * 0.01,
      w * 0.93, y + a * 0.095,
      w * 0.85, y + a * 0.09,
    );
    path.cubicTo(
      w * 0.78, y + a * 0.085,
      w * 0.76, y + a * 0.02,
      w * 0.69, y + a * 0.028,
    );
    path.cubicTo(
      w * 0.62, y + a * 0.036,
      w * 0.60, y + a * 0.12,
      w * 0.51, y + a * 0.11,
    );
    path.cubicTo(
      w * 0.42, y + a * 0.10,
      w * 0.41, y + a * 0.018,
      w * 0.33, y + a * 0.03,
    );
    path.cubicTo(
      w * 0.26, y + a * 0.04,
      w * 0.24, y + a * 0.125,
      w * 0.16, y + a * 0.11,
    );
    path.cubicTo(
      w * 0.09, y + a * 0.096,
      w * 0.07, y + a * 0.02,
      0, y + a * 0.03,
    );
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ClarionColors.water);

    final drip = dripPath(size);
    canvas.drawPath(
      drip.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0x223A5A70)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawPath(drip, Paint()..color = ClarionColors.card);
    canvas.drawPath(
      dripEdge(size),
      Paint()
        ..color = Colors.white.withOpacity(0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SoftPlayerCard extends StatelessWidget {
  const SoftPlayerCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.bottom,
    this.onBack,
    this.onMenu,
    this.spinning = false,
    this.disc,
  });

  final String title;
  final String subtitle;
  final Widget bottom;
  final VoidCallback? onBack;
  final VoidCallback? onMenu;
  final bool spinning;
  final Widget? disc;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final discSize = (constraints.maxWidth * 0.50)
            .clamp(132.0, math.min(208.0, constraints.maxHeight * 0.34));
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(42),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB7C3D0).withOpacity(0.55),
                blurRadius: 28,
                offset: const Offset(10, 16),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.85),
                blurRadius: 18,
                offset: const Offset(-8, -8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(42),
            child: Stack(
              children: [
                const Positioned.fill(child: DripSurface()),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                      child: Row(
                        children: [
                          SoftCircleButton(
                            icon: Icons.arrow_back_rounded,
                            onPressed: onBack,
                            size: 44,
                            iconSize: 20,
                            iconColor: ClarionColors.muted,
                          ),
                          const Spacer(),
                          SoftCircleButton(
                            icon: Icons.menu_rounded,
                            onPressed: onMenu,
                            size: 44,
                            iconSize: 20,
                            iconColor: ClarionColors.muted,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 11,
                      child: Center(
                        child: Transform.translate(
                          offset: const Offset(0, 10),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: disc ??
                                AlbumDisc(size: discSize, spinning: spinning),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 12,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: ClarionColors.ink,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontStyle: FontStyle.italic,
                                color: ClarionColors.muted,
                              ),
                            ),
                            const SizedBox(height: 18),
                            bottom,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SoftSeekBar extends StatelessWidget {
  const SoftSeekBar({
    super.key,
    required this.progress,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final double progress;
  final Duration position;
  final Duration duration;
  final ValueChanged<double> onSeek;

  static String _clock(Duration value) {
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (value.inHours > 0) {
      final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
      return '${value.inHours}:$minutes:$seconds';
    }
    return '${value.inMinutes}:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              _clock(position),
              style: const TextStyle(
                color: ClarionColors.muted,
                fontSize: 12,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const Spacer(),
            Text(
              _clock(duration),
              style: const TextStyle(
                color: ClarionColors.muted,
                fontSize: 12,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                const pad = 8.5;
                final width = constraints.maxWidth - pad * 2;
                onSeek(((details.localPosition.dx - pad) / width).clamp(0.0, 1.0));
              },
              onHorizontalDragUpdate: (details) {
                const pad = 8.5;
                final width = constraints.maxWidth - pad * 2;
                onSeek(((details.localPosition.dx - pad) / width).clamp(0.0, 1.0));
              },
              child: SizedBox(
                height: 24,
                width: constraints.maxWidth,
                child: CustomPaint(
                  painter: _SeekTrackPainter(progress.clamp(0.0, 1.0)),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SeekTrackPainter extends CustomPainter {
  const _SeekTrackPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    const pad = 8.5;
    final left = pad;
    final right = size.width - pad;
    final x = left + (right - left) * progress;
    final track = RRect.fromLTRBR(left, cy - 2.2, right, cy + 2.2, const Radius.circular(4));
    canvas.drawRRect(track, Paint()..color = Colors.white);
    canvas.drawRRect(
      RRect.fromLTRBR(left, cy - 2.2, x, cy + 2.2, const Radius.circular(4)),
      Paint()..color = ClarionColors.accent,
    );
    canvas.drawCircle(
      Offset(x, cy + 3),
      9,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(Offset(x, cy), 8.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _SeekTrackPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class SoftControlRow extends StatelessWidget {
  const SoftControlRow({
    super.key,
    required this.left,
    required this.center,
    required this.right,
  });

  final Widget left;
  final Widget center;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [left, center, right],
    );
  }
}
