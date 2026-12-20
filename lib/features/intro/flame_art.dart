import 'dart:ui';

/// The top of the fire that burns the name away: three smooth tongues like the
/// flame of the app icon, pink with a cream border. Below it all is pink.
///
/// The paths are built once for a screen [width]. They hold still; the painter
/// moves and sways them. The cream tongues stand on y = 0 and point upwards.
class FlameArt {
  FlameArt(this.width)
    : border = _wall(_border, width, base: 0, floor: 0.3),
      core = _wall(_core, width, base: _coreBase, floor: 0.4);

  final double width;
  final Path border;
  final Path core;

  // Everything below is in fractions of the width.
  static const double _coreBase = 0.10;
  static const double _notch = 0.06;

  /// How much of each tongue's width goes to the rounded gaps beside it.
  static const double _gap = 0.06;

  static const List<_Tongue> _border = [
    (from: -0.18, to: 0.26, tall: 0.50),
    (from: 0.26, to: 0.80, tall: 0.82),
    (from: 0.80, to: 1.22, tall: 0.56),
  ];
  static const List<_Tongue> _core = [
    (from: -0.16, to: 0.26, tall: 0.40),
    (from: 0.26, to: 0.78, tall: 0.68),
    (from: 0.80, to: 1.20, tall: 0.46),
  ];

  /// From the valleys up to the highest tip, in dp.
  double get above => 0.84 * width;

  /// From here down the fire is pink from side to side, in dp.
  double get below => (_coreBase + _notch) * width;

  /// A level that the border covers from side to side, in dp.
  double get covered => 0.08 * width;

  /// A row of tongues, filled down to [floor]. Rounded notches part them, as
  /// in the icon.
  static Path _wall(
    List<_Tongue> tongues,
    double w, {
    required double base,
    required double floor,
  }) {
    final path = Path()
      ..moveTo(tongues.first.from * w, floor * w)
      ..lineTo(tongues.first.from * w, base * w);
    for (final tongue in tongues) {
      final span = tongue.to - tongue.from;
      final start = tongue.from + _gap * span;
      // Up the round left side to the tip, then down the hollow right side.
      Offset at(double across, double up) =>
          Offset(
            start + across * span * (1 - 2 * _gap),
            base - up * tongue.tall,
          ) *
          w;
      final [a, b, c, tip, d, e, f] = [
        at(0, 0),
        at(-0.22, 0.50),
        at(0.74, 0.46),
        at(0.80, 1),
        at(0.98, 0.72),
        at(0.70, 0.42),
        at(1, 0),
      ];
      path
        ..quadraticBezierTo(tongue.from * w, (base + _notch) * w, a.dx, a.dy)
        ..cubicTo(b.dx, b.dy, c.dx, c.dy, tip.dx, tip.dy)
        ..cubicTo(d.dx, d.dy, e.dx, e.dy, f.dx, f.dy);
    }
    return path
      ..lineTo(tongues.last.to * w, base * w)
      ..lineTo(tongues.last.to * w, floor * w)
      ..close();
  }
}

typedef _Tongue = ({double from, double to, double tall});
