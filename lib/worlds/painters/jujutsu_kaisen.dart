import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

/// A brushed ink circle with one red orb going round on it.
class InkCircle extends CustomPainter {
  InkCircle(this.world, this.entrance, this.idle)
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
    (-25, 2, 0.12, 0.62, 0.16),
    (17, 4, 0.16, 0.97, 0.16),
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

    final angle = idle.value * 2 * pi - pi * 0.15;
    canvas.drawCircle(
      center + Offset(cos(angle) * radii.dx, sin(angle) * radii.dy),
      size.width * 0.04 * t,
      Paint()..color = world.accent,
    );
  }

  @override
  bool shouldRepaint(InkCircle old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
