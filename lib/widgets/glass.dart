import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/clarion_theme.dart';

class GlassWallpaper extends StatelessWidget {
  const GlassWallpaper({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(color: ClarionColors.canvas);
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 16,
    this.blur = 8,
    this.padding,
    this.tint,
    this.onTap,
  });

  final Widget child;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final panel = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: tint ?? const Color(0xF2FFFFFF),
            border: Border.all(color: const Color(0xFFE6EBF1)),
          ),
          child: padding == null ? child : Padding(padding: padding!, child: child),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: onTap == null
          ? panel
          : Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap, borderRadius: borderRadius, child: panel),
            ),
    );
  }
}

class GlassCircle extends StatelessWidget {
  const GlassCircle({
    super.key,
    required this.child,
    this.size = 48,
    this.onPressed,
    this.blur = 6,
    this.tint,
  });

  final Widget child;
  final double size;
  final VoidCallback? onPressed;
  final double blur;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final body = ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tint ?? const Color(0xF2FFFFFF),
            border: Border.all(color: const Color(0xFFE6EBF1)),
          ),
          child: child,
        ),
      ),
    );

    if (onPressed == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(customBorder: const CircleBorder(), onTap: onPressed, child: body),
    );
  }
}
