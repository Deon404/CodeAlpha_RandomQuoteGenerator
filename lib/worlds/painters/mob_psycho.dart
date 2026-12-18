import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show VertexMode, Vertices;

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../../core/app_text.dart';
import '../anime_world.dart';

/// Wavy bands of psychic energy, and a counter that runs up to 100%.
class PsychicBands extends CustomPainter {
  PsychicBands(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const Offset _focus = Offset(0.70, 0.30);
  static const double _step = 34;

  /// Bands repeat after this many: teal, empty, pink, empty.
  static const int _cycle = 4;
  static const int _points = 180;

  /// Direction of each point; the last one closes the ring.
  static final List<double> _angles = [
    for (var i = 0; i <= _points; i++) i / _points * 2 * pi,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    final focus = _focus.scale(size.width, size.height);
    final reach = size.longestSide * 0.95 * t;
    final shift = idle.value % 1 * _cycle;

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(focus.dx, focus.dy);
    final paint = Paint();
    for (var i = -_cycle; (i + shift) * _step < reach; i += 2) {
      final inner = max(0.0, (i + shift) * _step);
      final outer = min(reach, (i + 1 + shift) * _step);
      if (outer <= inner) continue;
      final color = i % _cycle == 0 ? world.second : world.accent;
      paint.color = color.withValues(alpha: 0.17);
      // Triangles touch only the band itself. A path with a hole would make
      // the GPU go over the whole screen for every band.
      final band = Vertices.raw(VertexMode.triangleStrip, _band(inner, outer));
      canvas.drawVertices(band, BlendMode.src, paint);
      band.dispose();
    }
    canvas.restore();
    _counter(canvas, size, t);
  }

  /// The strip between two wavy lines about [inner] and [outer] from the
  /// focus. Their shape depends only on the radius, so a band changes smoothly
  /// as it drifts outwards.
  Float32List _band(double inner, double outer) {
    final points = Float32List((_points + 1) * 4);
    for (var i = 0; i <= _points; i++) {
      final a = _angles[i], x = cos(a), y = sin(a);
      final near = _contour(a, inner), far = _contour(a, outer);
      points
        ..[i * 4] = x * near
        ..[i * 4 + 1] = y * near
        ..[i * 4 + 2] = x * far
        ..[i * 4 + 3] = y * far;
    }
    return points;
  }

  double _contour(double angle, double radius) =>
      radius *
      (1 +
          0.13 * sin(3 * angle + radius / 260) +
          0.06 * sin(7 * angle - radius / 200) +
          0.03 * sin(11 * angle + radius / 150));

  void _counter(Canvas canvas, Size size, double t) {
    final painter = TextPainter(
      text: TextSpan(
        text: '${(t * 100).round()}%',
        style: AppText.character.copyWith(fontSize: 38, color: world.accent),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(
        canvas,
        Offset(size.width - 18 - painter.width, size.height * 0.125),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(PsychicBands old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
