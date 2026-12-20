import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

/// A big brushed spiral that unwinds and then sways.
class BrushSpiral extends CustomPainter {
  BrushSpiral(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const Offset _center = Offset(0.80, 0.31);
  static const double _turns = 3.4;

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

  @override
  bool shouldRepaint(BrushSpiral old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
