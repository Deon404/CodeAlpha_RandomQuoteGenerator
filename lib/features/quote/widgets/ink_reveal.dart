import 'dart:math';

import 'package:flutter/material.dart';

/// Floods [child] over what is below it, as ink spreading from [origin].
class InkReveal extends StatelessWidget {
  const InkReveal({
    super.key,
    required this.progress,
    required this.origin,
    required this.seed,
    required this.child,
  });

  final Animation<double> progress;

  /// Null means the centre.
  final Offset? origin;

  /// Gives each splash its own shape.
  final int seed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _InkClipper(progress, origin, _InkBlob(seed)),
      child: RepaintBoundary(child: child),
    );
  }
}

class _InkClipper extends CustomClipper<Path> {
  _InkClipper(this.progress, this.origin, this.blob) : super(reclip: progress);

  final Animation<double> progress;
  final Offset? origin;
  final _InkBlob blob;

  @override
  Path getClip(Size size) {
    final t = progress.value;
    if (t <= 0) return Path();
    if (t >= 1) return Path()..addRect(Offset.zero & size);
    final center = origin ?? size.center(Offset.zero);
    final reach = [
      Offset.zero,
      size.topRight(Offset.zero),
      size.bottomLeft(Offset.zero),
      size.bottomRight(Offset.zero),
    ].map((corner) => (corner - center).distance).reduce(max);
    return blob.path(center, reach / _InkBlob.minRadius * t);
  }

  @override
  bool shouldReclip(_InkClipper old) =>
      old.progress != progress || old.origin != origin || old.blob != blob;
}

/// A rough-edged circle.
class _InkBlob {
  _InkBlob(int seed) {
    final random = Random(seed);
    final phases = [for (var i = 0; i < 4; i++) random.nextDouble() * 2 * pi];
    for (var i = 0; i < _points; i++) {
      final angle = i / _points * 2 * pi;
      final wobble =
          0.04 * sin(3 * angle + phases[0]) +
          0.03 * sin(7 * angle + phases[1]) +
          0.02 * sin(13 * angle + phases[2]) +
          0.01 * sin(29 * angle + phases[3]);
      _edge.add(Offset.fromDirection(angle, 1 + wobble));
    }
  }

  /// The edge never dips below this fraction of the radius.
  static const double minRadius = 0.9;
  static const int _points = 120;

  final List<Offset> _edge = [];

  Path path(Offset center, double radius) =>
      Path()..addPolygon([for (final p in _edge) center + p * radius], true);
}
