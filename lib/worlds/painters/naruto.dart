import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

/// A big brushed spiral that unwinds from a puff of smoke, and falling leaves.
class SpiralAndLeaves extends CustomPainter {
  SpiralAndLeaves(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const Offset _center = Offset(0.80, 0.31);
  static const double _turns = 3.4;
  static const int _leafCount = 9;

  static final Path _leaf = Path()
    ..moveTo(0, -11)
    ..quadraticBezierTo(10, -3, 0, 11)
    ..quadraticBezierTo(-10, -3, 0, -11)
    ..close();

  double _spiralDrawn = -1;
  Size? _laidOutFor;
  final Path _spiral = Path();

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    if (_spiralDrawn != t || _laidOutFor != size) _buildSpiral(size, t);

    final center = _center.scale(size.width, size.height);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate((1 - t) * -2 + 0.10 * sin(idle.value * 2 * pi))
      ..drawPath(_spiral, Paint()..color = world.second.withValues(alpha: 0.80))
      ..restore();
    _smoke(canvas, center, size.width, t);
    _leaves(canvas, size, t);
  }

  void _buildSpiral(Size size, double t) {
    _spiralDrawn = t;
    _laidOutFor = size;
    _spiral.reset();
    final reach = size.width * 0.50;
    Offset at(double u) => Offset.fromDirection(
      u * _turns * 2 * pi,
      8 + reach * u + 3 * sin(u * 31),
    );
    for (final (offset, width, from, to) in const [
      (0.0, 19.0, 0.0, 1.0),
      (14.0, 3.0, 0.35, 0.92),
      (-14.0, 2.0, 0.50, 0.85),
    ]) {
      addStrand(
        _spiral,
        at,
        width: width,
        offset: offset,
        from: from,
        to: to,
        until: t,
        steps: 160,
      );
    }
  }

  /// Round clouds that burst outwards and are gone before the words settle.
  void _smoke(Canvas canvas, Offset center, double width, double t) {
    if (t >= 1) return;
    final paint = Paint()
      ..color = world.onAccent.withValues(alpha: 0.85 * (1 - t));
    for (var i = 0; i < 9; i++) {
      canvas.drawCircle(
        center + Offset.fromDirection(i / 9 * 2 * pi, width * 0.30 * t),
        width * (0.05 + (i.isEven ? 0.10 : 0.07) * t),
        paint,
      );
    }
  }

  void _leaves(Canvas canvas, Size size, double t) {
    final random = Random(5);
    final fill = Paint()..color = world.second.withValues(alpha: 0.9 * t);
    final vein = Paint()
      ..color = world.background.withValues(alpha: t)
      ..strokeWidth = 1.2;
    for (var i = 0; i < _leafCount; i++) {
      final x = random.nextDouble();
      final start = (i + random.nextDouble() * 0.6) / _leafCount;
      final turn = random.nextDouble() * 2 * pi;
      final scale = 0.7 + 0.6 * random.nextDouble();
      final fall = (start + idle.value) % 1;
      canvas
        ..save()
        ..translate(
          size.width * x + 26 * sin(fall * 4 * pi + turn),
          // Starts and ends off screen.
          size.height * (-0.04 + 1.08 * fall),
        )
        ..rotate(turn + fall * 2 * pi)
        ..scale(scale)
        ..drawPath(_leaf, fill)
        ..drawLine(const Offset(0, -7), const Offset(0, 14), vein)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(SpiralAndLeaves old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
