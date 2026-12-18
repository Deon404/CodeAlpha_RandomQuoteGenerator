import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'intro_motion.dart';
import 'logo_art.dart';
import 'logo_painter.dart';

/// The animated name shown once when the app opens. A tap skips to the end.
///
/// With reduced motion it is left out.
class LogoIntro extends StatefulWidget {
  const LogoIntro({super.key, required this.onReveal, required this.onDone});

  /// Called once when the first quote should start appearing underneath.
  final VoidCallback onReveal;

  /// Called once when nothing of the intro is left on screen.
  final VoidCallback onDone;

  @override
  State<LogoIntro> createState() => _LogoIntroState();
}

class _LogoIntroState extends State<LogoIntro>
    with SingleTickerProviderStateMixin {
  late final _progress =
      AnimationController(
          vsync: this,
          duration: IntroMotion.duration,
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addListener(_onTick)
        ..addStatusListener((status) {
          if (status.isCompleted) widget.onDone();
        });

  LogoArt? _art;
  double? _width;
  bool _revealed = false;

  /// How many of [IntroMotion.sounds] have had their turn.
  int _soundsDone = 0;

  static const double _margin = 32;
  static const double _maxWidth = 440;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = min(
      MediaQuery.sizeOf(context).width - 2 * _margin,
      _maxWidth,
    );
    // Some phones report no size until the first real frame.
    if (width > 0 && width != _width) {
      _width = width;
      _art?.dispose();
      _art = LogoArt(width, MediaQuery.devicePixelRatioOf(context));
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _progress.stop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _reveal();
        widget.onDone();
      });
    } else if (_art != null && !_progress.isAnimating && _progress.value == 0) {
      _progress.forward();
    }
  }

  void _onTick() {
    final ms = _progress.value * IntroMotion.total;
    const sounds = IntroMotion.sounds;
    while (_soundsDone < sounds.length && sounds[_soundsDone].ms <= ms) {
      final next = sounds[_soundsDone++];
      next.sound.play(rate: next.rate);
    }
    if (_progress.value >= IntroMotion.reveal) _reveal();
  }

  void _reveal() {
    if (_revealed) return;
    _revealed = true;
    widget.onReveal();
  }

  void _skip() {
    if (_progress.value < IntroMotion.skipTo) {
      // Only the blade is still to be heard.
      _soundsDone = IntroMotion.sounds.length - 1;
      _progress.forward(from: IntroMotion.skipTo);
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _art?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = _art;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Semantics(
        label: 'Kotodama',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: _skip,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: art == null ? null : LogoPainter(art, _progress),
            ),
          ),
        ),
      ),
    );
  }
}
