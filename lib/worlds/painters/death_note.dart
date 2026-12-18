import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// A ruled notebook page with a red margin line.
class NotebookLines extends CustomPainter {
  NotebookLines(this.world);

  final AnimeWorld world;

  static const double _spacing = 32;
  static const double _margin = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final rule = Paint()
      ..color = world.text.withValues(alpha: 0.13)
      ..strokeWidth = 1;
    for (var y = _spacing * 3; y < size.height; y += _spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    final margin = Paint()
      ..color = world.accent.withValues(alpha: 0.55)
      ..strokeWidth = 1.5;
    for (final x in [_margin, _margin + 4]) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), margin);
    }
  }

  @override
  bool shouldRepaint(NotebookLines old) => old.world != world;
}

/// Ink dropped in the top right corner: it lands, runs down and slowly swells.
class InkBlots extends CustomPainter {
  InkBlots(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  /// Position as a fraction of the screen, then radius in dp.
  static const List<(double, double, double)> _blots = [
    (0.90, 0.135, 30),
    (0.79, 0.105, 7),
    (0.97, 0.215, 11),
    (0.825, 0.185, 4),
    (0.76, 0.150, 2.5),
    (0.93, 0.255, 3),
  ];

  /// Runs of ink below the big blot: x offset, width, length in dp.
  static const List<(double, double, double)> _runs = [
    (-12, 5, 74),
    (3, 7, 128),
    (15, 4, 52),
  ];

  static final List<Path> _shapes = [
    for (var i = 0; i < _blots.length; i++) _blotShape(i),
  ];

  /// A rough circle of radius 1.
  static Path _blotShape(int seed) {
    final random = Random(seed);
    final a = random.nextDouble() * 2 * pi, b = random.nextDouble() * 2 * pi;
    return Path()..addPolygon([
      for (var i = 0; i < 48; i++)
        Offset.fromDirection(
          i / 48 * 2 * pi,
          1 +
              0.09 * sin(i / 48 * 6 * pi + a) +
              0.05 * sin(i / 48 * 14 * pi + b),
        ),
    ], true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    final ink = Paint()..color = world.text;
    final swell = 0.5 - 0.5 * cos(idle.value * 2 * pi);

    final (bx, by, bigRadius) = _blots.first;
    final big = Offset(bx * size.width, by * size.height);
    for (final (dx, width, length) in _runs) {
      final reach = (bigRadius + length) * t + 14 * swell * t;
      final bottom = big + Offset(dx, reach);
      canvas
        ..drawRRect(
          RRect.fromLTRBR(
            big.dx + dx - width / 2,
            big.dy,
            big.dx + dx + width / 2,
            bottom.dy,
            Radius.circular(width / 2),
          ),
          ink,
        )
        // The drop hanging at the end.
        ..drawCircle(bottom, width * 0.75, ink);
    }

    for (var i = 0; i < _blots.length; i++) {
      final (x, y, radius) = _blots[i];
      // Only the big blot keeps spreading.
      final scale = radius * t * (i == 0 ? 1 + 0.12 * swell : 1);
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..scale(scale)
        ..drawPath(_shapes[i], ink)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(InkBlots old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
