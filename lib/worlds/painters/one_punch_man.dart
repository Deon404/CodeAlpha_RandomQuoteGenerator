import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// A few speed lines from behind the portrait, and halftone in one corner.
class ImpactLines extends CustomPainter {
  ImpactLines(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  /// Where the lines come from, as fractions of the screen.
  static const Offset _focus = Offset(0.36, 0.30);

  static const double _dotSpacing = 15;
  static const double _maxDot = 12;
  static const int _dotSizes = 10;

  Size? _laidOutFor;
  final Path _lines = Path();
  final List<Float32List> _dots = [];

  @override
  void paint(Canvas canvas, Size size) {
    if (_laidOutFor != size) _layOut(size);
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;

    final breathe = 1 + 0.14 * sin(idle.value * 2 * pi);
    final dot = Paint()
      ..color = world.accent.withValues(alpha: 0.20 * t)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _dots.length; i++) {
      dot.strokeWidth = _maxDot * (i + 1) / _dotSizes * breathe;
      canvas.drawRawPoints(PointMode.points, _dots[i], dot);
    }

    // The burst grows out of the focus, then holds.
    final focus = _focus.scale(size.width, size.height);
    final white = Paint()..color = world.second.withValues(alpha: 0.5);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(focus.dx, focus.dy)
      ..scale(t);
    canvas
      ..drawPath(_lines, white)
      ..restore();
  }

  void _layOut(Size size) {
    _laidOutFor = size;
    final random = Random(1);
    final reach = size.longestSide * 1.2;

    _lines.reset();
    const count = 14;
    for (var i = 0; i < count; i++) {
      final angle = (i + random.nextDouble() * 0.5) / count * 2 * pi;
      final start = size.width * (0.40 + random.nextDouble() * 0.22);
      final halfWidth = 0.018 * (0.5 + random.nextDouble());
      _lines.addPolygon([
        Offset.fromDirection(angle, start),
        Offset.fromDirection(angle - halfWidth, reach),
        Offset.fromDirection(angle + halfWidth, reach),
      ], true);
    }

    // Halftone: dots grow towards the top right corner.
    final bySize = List.generate(_dotSizes, (_) => <double>[]);
    var row = 0;
    for (var y = 0.0; y < size.height + _dotSpacing; y += _dotSpacing / 2) {
      for (
        var x = row.isEven ? 0.0 : _dotSpacing / 2;
        x < size.width + _dotSpacing;
        x += _dotSpacing
      ) {
        final u = x / size.width, v = y / size.height;
        final strength = 1 - Offset(1 - u, v * 1.9).distance / 0.75;
        final index = (strength * _dotSizes).floor();
        if (index < 0) continue;
        bySize[min(index, _dotSizes - 1)].addAll([x, y]);
      }
      row++;
    }
    _dots
      ..clear()
      ..addAll(bySize.map(Float32List.fromList));
  }

  @override
  bool shouldRepaint(ImpactLines old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
