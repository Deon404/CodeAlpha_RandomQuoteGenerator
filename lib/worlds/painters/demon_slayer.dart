import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

/// One brushed sword arc that sways like water.
class BrushArc extends CustomPainter {
  BrushArc(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const double _sway = 7;

  Size? _laidOutFor;
  double _arcDrawn = -1;
  final Path _arc = Path();

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    if (_arcDrawn != t || _laidOutFor != size) _buildArc(size, t);
    final turn = idle.value * 2 * pi;
    canvas
      ..save()
      ..translate(_sway * sin(turn), _sway * cos(turn))
      ..drawPath(_arc, Paint()..color = world.second.withValues(alpha: 0.75))
      ..restore();
  }

  /// A brush stroke along a curve from the top right, drawn up to [t].
  void _buildArc(Size size, double t) {
    _arcDrawn = t;
    _laidOutFor = size;
    _arc.reset();
    final start = Offset(size.width * 1.04, size.height * 0.06);
    final control = Offset(size.width * 1.02, size.height * 0.43);
    final end = Offset(size.width * -0.06, size.height * 0.53);

    Offset at(double u) =>
        start * ((1 - u) * (1 - u)) +
        control * (2 * u * (1 - u)) +
        end * (u * u);

    // One broad stroke and thinner bristles that leave the brush beside it:
    // offset, width, where it starts and where it ends.
    const strands = [
      (0.0, 17.0, 0.0, 1.0),
      (-16.0, 4.5, 0.10, 0.86),
      (-23.0, 2.0, 0.22, 0.72),
      (14.0, 3.0, 0.30, 0.94),
      (20.0, 1.5, 0.42, 0.80),
    ];
    for (final (offset, width, from, to) in strands) {
      addStrand(
        _arc,
        at,
        width: width,
        offset: offset,
        from: from,
        to: to,
        until: t,
      );
    }
  }

  @override
  bool shouldRepaint(BrushArc old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
