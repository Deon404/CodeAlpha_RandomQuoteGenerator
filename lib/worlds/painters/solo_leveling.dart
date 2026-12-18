import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// A thin game window around the words, with shadow flames rising from below.
class SystemWindow extends CustomPainter {
  SystemWindow(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  /// Layers from back to front: height as a share of the screen, flames
  /// across the width, opacity.
  static const List<(double, int, double)> _layers = [
    (0.34, 5, 0.14),
    (0.25, 7, 0.20),
    (0.155, 9, 0.55),
  ];

  static const double _inset = 10;
  static const double _cut = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    for (var i = 0; i < _layers.length; i++) {
      _flames(canvas, size, i, t);
    }
    _sparks(canvas, size, t);
    _window(canvas, size, t);
  }

  void _flames(Canvas canvas, Size size, int layer, double t) {
    final (share, count, opacity) = _layers[layer];
    final random = Random(layer + 3);
    final height = size.height * share * t;
    final width = size.width / count;
    final path = Path()
      ..moveTo(-width, size.height)
      ..lineTo(-width, size.height - height * 0.2);
    for (var i = -1; i <= count; i++) {
      final phase = random.nextDouble() * 2 * pi;
      final reach = 0.55 + 0.45 * random.nextDouble();
      final sway = sin(idle.value * 4 * pi + phase);
      final lick = 1 + 0.12 * sin(idle.value * 6 * pi + phase);
      final left = i * width, base = size.height - height * 0.2;
      final tip = Offset(
        left + width * (0.62 + 0.16 * sway),
        size.height - height * reach * lick,
      );
      final tall = base - tip.dy;
      // A full belly that leans over into a sharp tip.
      path
        ..cubicTo(
          left + width * 0.02,
          base - tall * 0.45,
          tip.dx - width * 0.10,
          base - tall * 0.50,
          tip.dx,
          tip.dy,
        )
        ..cubicTo(
          tip.dx + width * 0.06,
          base - tall * 0.55,
          left + width * 1.02,
          base - tall * 0.45,
          left + width,
          base,
        );
    }
    path
      ..lineTo(size.width + width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = world.second.withValues(alpha: opacity),
    );
  }

  void _sparks(Canvas canvas, Size size, double t) {
    final random = Random(8);
    final paint = Paint();
    for (var i = 0; i < 14; i++) {
      final x = random.nextDouble() * size.width;
      final radius = 1.2 + 1.8 * random.nextDouble();
      final rise = (random.nextDouble() + idle.value) % 1;
      // Invisible at both ends, so starting again cannot be seen.
      final strength = sin(pi * rise) * t;
      paint.color = world.accent.withValues(alpha: 0.35 * strength);
      canvas.drawCircle(
        Offset(
          x + 10 * sin(rise * 2 * pi + i),
          size.height * (0.95 - 0.55 * rise),
        ),
        radius,
        paint,
      );
    }
  }

  void _window(Canvas canvas, Size size, double t) {
    final frame = Rect.fromLTRB(
      _inset,
      size.height * 0.068,
      size.width - _inset,
      size.height * 0.862,
    );
    // Two lines meet: one runs clockwise from the top left corner, the other
    // from the bottom right. Both corners between them are cut.
    final first = Path()
      ..moveTo(frame.left, frame.top)
      ..lineTo(frame.right - _cut, frame.top)
      ..lineTo(frame.right, frame.top + _cut)
      ..lineTo(frame.right, frame.bottom);
    final second = Path()
      ..moveTo(frame.right, frame.bottom)
      ..lineTo(frame.left + _cut, frame.bottom)
      ..lineTo(frame.left, frame.bottom - _cut)
      ..lineTo(frame.left, frame.top);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = world.accent.withValues(alpha: 0.6);
    for (final side in [first, second]) {
      final metric = side.computeMetrics().single;
      canvas.drawPath(metric.extractPath(0, metric.length * t), line);
    }

    // Heavy marks at the corners that are not cut, and beside those that are.
    final mark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = world.accent.withValues(alpha: t);
    final long = 34 * t;
    canvas
      ..drawPath(
        Path()
          ..moveTo(frame.left, frame.top + long)
          ..lineTo(frame.left, frame.top)
          ..lineTo(frame.left + long, frame.top),
        mark,
      )
      ..drawPath(
        Path()
          ..moveTo(frame.right, frame.bottom - long)
          ..lineTo(frame.right, frame.bottom)
          ..lineTo(frame.right - long, frame.bottom),
        mark,
      )
      ..drawLine(
        Offset(frame.right - _cut - 4, frame.top - 4),
        Offset(
          frame.right - _cut - 4 + (_cut + 8) * t,
          frame.top - 4 + (_cut + 8) * t,
        ),
        mark,
      );

    // A row of level pips in the right strip.
    final pips = Paint()..color = world.accent;
    for (var i = 0; i < 6; i++) {
      final on = (t * 6 - i).clamp(0.0, 1.0);
      pips.color = world.accent.withValues(alpha: 0.75 * on);
      canvas.drawRect(
        Rect.fromLTWH(
          frame.right - 18,
          frame.top + size.height * 0.10 + i * 13,
          i.isEven ? 10 : 6,
          5,
        ),
        pips,
      );
    }
  }

  @override
  bool shouldRepaint(SystemWindow old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
