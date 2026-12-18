import 'dart:math';
import 'dart:ui';

/// Adds one brush strand to [path], following [at] from 0 to 1.
///
/// The strand lies [offset] dp beside the curve, covers [from] to [to], and
/// is drawn only as far as [until]. It is thickest in the middle.
void addStrand(
  Path path,
  Offset Function(double u) at, {
  required double width,
  double offset = 0,
  double from = 0,
  double to = 1,
  double until = 1,
  int steps = 48,
}) {
  final end = min(to, until);
  if (end <= from) return;
  final left = <Offset>[], right = <Offset>[];
  for (var i = 0; i <= steps; i++) {
    final u = from + (end - from) * i / steps;
    final along = ((u - from) / (to - from)).clamp(0.0, 1.0);
    final half = width / 2 * pow(sin(pi * along), 0.7);
    final direction = at(u + 0.001) - at(u - 0.001);
    final normal = Offset(-direction.dy, direction.dx) / direction.distance;
    final center = at(u) + normal * offset;
    left.add(center + normal * half);
    right.add(center - normal * half);
  }
  path.addPolygon([...left, ...right.reversed], true);
}
