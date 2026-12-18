import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

typedef _Cell = ({Offset at, double radius, int seed});

/// Living cells that split from one blob, the largest with an eye in it.
class LivingCells extends CustomPainter {
  LivingCells(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  /// Position and radius as fractions of the screen size and width.
  static const List<_Cell> _cells = [
    (at: Offset(0.88, 0.25), radius: 0.27, seed: 1),
    (at: Offset(0.08, 0.99), radius: 0.33, seed: 2),
    (at: Offset(1.0, 0.905), radius: 0.16, seed: 3),
    (at: Offset(0.80, 0.475), radius: 0.075, seed: 4),
    (at: Offset(0.95, 0.50), radius: 0.045, seed: 5),
    (at: Offset(0.62, 0.045), radius: 0.055, seed: 6),
  ];

  static const Offset _origin = Offset(0.55, 0.52);

  /// The eye opens once the cell has arrived.
  static const Interval _eyeOpens = Interval(0.75, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    for (var i = 0; i < _cells.length; i++) {
      final cell = _cells[i];
      final at = Offset.lerp(_origin, cell.at, t)!;
      final pulse = 0.05 * sin(idle.value * 4 * pi + cell.seed);
      canvas
        ..save()
        ..translate(at.dx * size.width, at.dy * size.height)
        ..scale(1 + pulse, 1 - pulse);
      final radius = cell.radius * size.width * (0.5 + 0.5 * t);
      _cell(canvas, cell, radius, t);
      if (i == 0) _eye(canvas, radius * 0.40, _eyeOpens.transform(t));
      canvas.restore();
    }
  }

  void _cell(Canvas canvas, _Cell cell, double radius, double t) {
    final body = _blob(cell.seed, radius);
    canvas
      ..drawPath(body, Paint()..color = world.second.withValues(alpha: 0.42))
      ..drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = world.text.withValues(alpha: 0.45),
      );
    if (radius < 40) {
      canvas.drawCircle(
        Offset.zero,
        radius * 0.3,
        Paint()..color = world.accent.withValues(alpha: 0.6),
      );
      return;
    }

    // Veins bend outwards from the middle.
    final veins = Path();
    for (var i = 0; i < 11; i++) {
      final angle = i / 11 * 2 * pi + cell.seed;
      final bend = i.isEven ? 0.5 : -0.4;
      final length = radius * (0.80 + 0.12 * sin(i * 2.3));
      addStrand(
        veins,
        (u) => Offset.fromDirection(
          angle + bend * u * u,
          radius * 0.42 + (length - radius * 0.42) * u,
        ),
        width: 3.6,
        until: t,
        steps: 14,
      );
    }
    canvas.drawPath(
      veins,
      Paint()..color = world.accent.withValues(alpha: 0.45),
    );
  }

  Path _blob(int seed, double radius) {
    const points = 60;
    final breath = idle.value * 2 * pi;
    return Path()..addPolygon([
      for (var i = 0; i < points; i++)
        Offset.fromDirection(
          i / points * 2 * pi,
          radius *
              (1 +
                  0.07 * sin(i / points * 6 * pi + seed + breath) +
                  0.04 * sin(i / points * 10 * pi + seed * 2 - breath)),
        ),
    ], true);
  }

  void _eye(Canvas canvas, double half, double open) {
    // One blink per loop, away from the point where the loop restarts.
    final blink = 1 - (1 - ((idle.value - 0.6) / 0.018).abs()).clamp(0.0, 1.0);
    final lid = half * 1.25 * open * blink;
    final shape = Path()
      ..moveTo(-half, 0)
      ..quadraticBezierTo(0, -lid, half, 0)
      ..quadraticBezierTo(0, lid, -half, 0)
      ..close();
    final look = Offset(sin(idle.value * 2 * pi) * half * 0.16, 0);
    canvas
      ..drawPath(shape, Paint()..color = world.onAccent)
      ..save()
      ..clipPath(shape)
      ..drawCircle(look, half * 0.46, Paint()..color = world.accent)
      ..drawOval(
        Rect.fromCenter(center: look, width: half * 0.2, height: half * 0.7),
        Paint()..color = world.text,
      )
      ..restore()
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round
          ..color = world.text,
      );
  }

  @override
  bool shouldRepaint(LivingCells old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
