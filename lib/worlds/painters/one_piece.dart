import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// Open sea under a bright sun, with a dotted route to a red cross.
class SeaAndRoute extends CustomPainter {
  SeaAndRoute(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const Offset _sun = Offset(0.87, 0.145);
  static const int _rays = 14;

  /// The route stays in the strip beside the portrait.
  static const Offset _cross = Offset(0.87, 0.285);

  /// Waves from back to front: water line, height in dp, waves across the
  /// width, share of white over the sea.
  static const List<(double, double, double, double)> _waves = [
    (0.835, 9, 1.5, 0.10),
    (0.875, 11, 1.1, 0.12),
    (0.925, 13, 0.8, 0.14),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    _sunlight(canvas, size, t);
    _route(canvas, size, t);
    final rise = (1 - t) * size.height * 0.2;
    for (var i = 0; i < _waves.length; i++) {
      if (i == 1) _boat(canvas, size, rise);
      _wave(canvas, size, i, rise);
    }
  }

  void _sunlight(Canvas canvas, Size size, double t) {
    final sun = _sun.scale(size.width, size.height);
    final reach = size.longestSide * t;
    final rays = Path();
    // One turn of the loop moves each ray to where the next one was.
    final turn = idle.value % 1 * 2 * pi / _rays;
    for (var i = 0; i < _rays; i++) {
      final angle = i / _rays * 2 * pi + turn;
      rays
        ..moveTo(0, 0)
        ..relativeLineTo(cos(angle) * reach, sin(angle) * reach)
        ..lineTo(cos(angle + 0.2) * reach, sin(angle + 0.2) * reach)
        ..close();
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(sun.dx, sun.dy)
      ..drawPath(rays, Paint()..color = world.accent.withValues(alpha: 0.11))
      ..drawCircle(
        Offset.zero,
        size.width * 0.085 * t,
        Paint()..color = world.accent,
      )
      ..drawCircle(
        Offset.zero,
        size.width * 0.112 * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = world.accent.withValues(alpha: 0.6),
      )
      ..restore();
  }

  void _route(Canvas canvas, Size size, double t) {
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);
    final end = _cross.scale(size.width, size.height);
    final path = Path()..moveTo(p(0.70, 0.525).dx, p(0.70, 0.525).dy);
    final a = p(0.93, 0.53), b = p(0.90, 0.45);
    final c = p(0.78, 0.39), d = p(0.95, 0.38);
    path
      ..quadraticBezierTo(a.dx, a.dy, b.dx, b.dy)
      ..cubicTo(c.dx, c.dy, d.dx, d.dy, end.dx, end.dy + 24);
    final metric = path.computeMetrics().single;
    final dash = Paint()
      ..color = world.accent
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (var s = 0.0; s < metric.length * t; s += 13) {
      final tangent = metric.getTangentForOffset(s)!;
      canvas.drawLine(
        tangent.position,
        tangent.position + tangent.vector * 5,
        dash,
      );
    }

    // The cross is stamped once the route gets there.
    final stamp = const Interval(0.85, 1).transform(t);
    if (stamp == 0) return;
    final arm = size.width * 0.04 * (2 - stamp);
    final red = Paint()
      ..color = world.second.withValues(alpha: stamp)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(end - Offset(arm, arm), end + Offset(arm, arm), red)
      ..drawLine(end + Offset(arm, -arm), end + Offset(-arm, arm), red);
  }

  double _level(Size size, int wave, double x) {
    final (line, height, count, _) = _waves[wave];
    final direction = wave.isEven ? 1 : -1;
    final phase =
        x / size.width * count * 2 * pi +
        wave * 2 +
        direction * idle.value * 4 * pi;
    // Pointed crests and wide troughs.
    return size.height * line - height * (2 * pow((sin(phase) + 1) / 2, 2) - 1);
  }

  void _wave(Canvas canvas, Size size, int wave, double rise) {
    final crest = Path()..moveTo(0, _level(size, wave, 0) + rise);
    for (var x = 6.0; x < size.width + 6; x += 6) {
      crest.lineTo(x, _level(size, wave, x) + rise);
    }
    final body = Path.from(crest)
      ..lineTo(size.width + 6, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        body,
        Paint()
          ..color = Color.alphaBlend(
            world.text.withValues(alpha: _waves[wave].$4),
            world.background,
          ),
      )
      ..drawPath(
        crest,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = world.text.withValues(alpha: 0.7),
      );
  }

  /// A small plain sailing boat riding the second wave.
  void _boat(Canvas canvas, Size size, double rise) {
    final x = size.width * 0.80;
    final level = _level(size, 1, x);
    final slope = (_level(size, 1, x + 8) - _level(size, 1, x - 8)) / 16;
    canvas
      ..save()
      ..translate(x, level + rise)
      ..rotate(slope * 0.5)
      ..drawPath(
        Path()
          ..moveTo(-22, -9)
          ..lineTo(22, -9)
          ..lineTo(14, 8)
          ..lineTo(-14, 8)
          ..close(),
        Paint()..color = world.onAccent,
      )
      ..drawPath(
        Path()
          ..moveTo(-2, -46)
          ..quadraticBezierTo(20, -30, 16, -13)
          ..lineTo(-2, -13)
          ..close(),
        Paint()..color = world.text,
      )
      ..drawPath(
        Path()
          ..moveTo(-5, -40)
          ..lineTo(-5, -13)
          ..lineTo(-18, -13)
          ..close(),
        Paint()..color = world.second,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(SeaAndRoute old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
