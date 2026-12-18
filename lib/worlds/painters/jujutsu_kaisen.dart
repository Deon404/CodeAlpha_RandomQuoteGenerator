import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

/// A brushed ink circle with a red and a blue orb orbiting through it.
class CursedOrbs extends CustomPainter {
  CursedOrbs(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const Offset _center = Offset(0.58, 0.33);

  /// Radii as fractions of the screen width and height.
  static const double _ringWidth = 0.35;
  static const double _ringHeight = 0.18;

  /// Bristles of the ring: offset, width, start, end, opacity.
  static const List<(double, double, double, double, double)> _bristles = [
    (0, 24, 0, 1, 0.20),
    (-17, 5, 0.04, 0.80, 0.16),
    (-25, 2, 0.12, 0.62, 0.16),
    (17, 4, 0.16, 0.97, 0.16),
    (25, 1.5, 0.30, 0.86, 0.16),
  ];

  /// Rough strokes across the bottom: height on screen, width, red or white.
  static const List<(double, double, bool)> _strokes = [
    (0.865, 20, true),
    (0.885, 6, true),
    (0.958, 30, false),
    (0.980, 8, true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    final center = _center.scale(size.width, size.height);
    final radii = Offset(size.width * _ringWidth, size.height * _ringHeight);

    for (final (offset, width, from, to, opacity) in _bristles) {
      final path = Path();
      addStrand(
        path,
        (u) {
          final angle = -0.35 * pi + u * 1.94 * pi;
          return center +
              Offset(cos(angle) * radii.dx, sin(angle) * radii.dy) *
                  (1 + 0.04 * sin(u * 9));
        },
        width: width,
        offset: offset,
        from: from,
        to: to,
        until: t,
        steps: 72,
      );
      canvas.drawPath(
        path,
        Paint()..color = world.text.withValues(alpha: opacity),
      );
    }

    for (final (y, width, red) in _strokes) {
      final path = Path();
      addStrand(
        path,
        (u) => Offset(
          size.width * (-0.08 + 1.16 * u),
          size.height * (y - 0.02 * u) + 4 * sin(u * 7 + y * 40),
        ),
        width: width,
        until: t,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = red
              ? world.accent.withValues(alpha: 0.5)
              : world.text.withValues(alpha: 0.12),
      );
    }

    final angle = idle.value * 2 * pi - pi * 0.15;
    for (final (color, turn) in [(world.accent, 0.0), (world.second, pi)]) {
      _orb(
        canvas,
        center +
            Offset(cos(angle + turn) * radii.dx, sin(angle + turn) * radii.dy),
        color,
        size.width * 0.062 * t,
      );
    }
  }

  void _orb(Canvas canvas, Offset at, Color color, double radius) {
    final glow = Rect.fromCircle(center: at, radius: radius * 2.6);
    canvas
      ..drawCircle(
        at,
        radius * 2.6,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.65), color.withValues(alpha: 0)],
          ).createShader(glow),
      )
      ..drawCircle(at, radius, Paint()..color = color)
      ..drawCircle(
        at - Offset(radius * 0.25, radius * 0.25),
        radius * 0.42,
        Paint()..color = world.text.withValues(alpha: 0.85),
      );
  }

  @override
  bool shouldRepaint(CursedOrbs old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
