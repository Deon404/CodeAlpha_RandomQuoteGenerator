import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// Speed lines bursting from behind the portrait, over breathing halftone.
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
  final List<Path> _lines = [];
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
    final white = Paint()..color = world.second.withValues(alpha: 0.62);
    final dark = Paint()..color = world.text.withValues(alpha: 0.85);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(focus.dx, focus.dy)
      ..scale(t);
    for (var i = 0; i < _lines.length; i++) {
      canvas.drawPath(_lines[i], i.isEven ? white : dark);
    }
    canvas.restore();
  }

  void _layOut(Size size) {
    _laidOutFor = size;
    final random = Random(1);
    final reach = size.longestSide * 1.2;

    _lines.clear();
    const count = 44;
    for (var i = 0; i < count; i++) {
      final angle = (i + random.nextDouble() * 0.7) / count * 2 * pi;
      final isWhite = i.isEven;
      // Dark lines stay clear of the quote below and the title top left.
      final nearWords = sin(angle) > 0.12 || cos(angle) < 0.15;
      if (!isWhite && nearWords) {
        _lines.add(Path());
        continue;
      }
      final start = size.width * (0.40 + random.nextDouble() * 0.22);
      final halfWidth = (isWhite ? 0.022 : 0.009) * (0.5 + random.nextDouble());
      _lines.add(
        Path()..addPolygon([
          Offset.fromDirection(angle, start),
          Offset.fromDirection(angle - halfWidth, reach),
          Offset.fromDirection(angle + halfWidth, reach),
        ], true),
      );
    }

    // Halftone: dots grow towards the top right and bottom left corners.
    final bySize = List.generate(_dotSizes, (_) => <double>[]);
    var row = 0;
    for (var y = 0.0; y < size.height + _dotSpacing; y += _dotSpacing / 2) {
      for (
        var x = row.isEven ? 0.0 : _dotSpacing / 2;
        x < size.width + _dotSpacing;
        x += _dotSpacing
      ) {
        final u = x / size.width, v = y / size.height;
        final topRight = 1 - Offset(1 - u, v * 1.9).distance / 0.75;
        final bottomLeft = 1 - Offset(u, (1 - v) * 3.2).distance / 0.95;
        final strength = max(topRight, bottomLeft);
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
