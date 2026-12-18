import 'package:flutter/material.dart';

import '../../../core/app_motion.dart';
import '../../../data/quote_repository.dart';
import '../../../worlds/anime_world.dart';

/// The character in a slanted manga panel that slides in from the left.
class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait({
    super.key,
    required this.name,
    required this.world,
    required this.reveal,
  });

  /// Image name in assets/characters.
  final String name;
  final AnimeWorld world;
  final Animation<double> reveal;

  /// Width divided by height.
  static const double aspectRatio = 0.78;

  @override
  Widget build(BuildContext context) {
    final entrance = reveal.drive(CurveTween(curve: AppMotion.portrait));
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: entrance,
        child: SlideTransition(
          position: entrance.drive(
            Tween(
              begin: const Offset(-AppMotion.portraitSlide, 0),
              end: Offset.zero,
            ),
          ),
          child: RepaintBoundary(
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: CustomPaint(
                painter: _PanelPainter(world.accent, filled: true),
                foregroundPainter: _PanelPainter(world.text, filled: false),
                child: ClipPath(
                  clipper: const _PanelClipper(),
                  child: Image.asset(
                    QuoteRepository.portraitPath(name),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => ColoredBox(color: world.accent),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _panel(Size size) => Path()
  ..addPolygon([
    Offset(0, size.height * 0.05),
    Offset(size.width, 0),
    Offset(size.width * 0.93, size.height * 0.96),
    Offset(0, size.height),
  ], true);

class _PanelClipper extends CustomClipper<Path> {
  const _PanelClipper();

  @override
  Path getClip(Size size) => _panel(size);

  @override
  bool shouldReclip(_PanelClipper old) => false;
}

/// The offset block behind the panel, or the line around it.
class _PanelPainter extends CustomPainter {
  _PanelPainter(this.color, {required this.filled});

  final Color color;
  final bool filled;

  static const Offset _blockOffset = Offset(10, 8);
  static const double _lineWidth = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (filled) {
      canvas.drawPath(_panel(size).shift(_blockOffset), paint);
    } else {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = _lineWidth;
      canvas.drawPath(_panel(size), paint);
    }
  }

  @override
  bool shouldRepaint(_PanelPainter old) =>
      old.color != color || old.filled != filled;
}
