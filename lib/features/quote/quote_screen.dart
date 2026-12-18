import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_motion.dart';
import '../../core/app_sound.dart';
import '../../core/app_spacing.dart';
import '../../data/quote.dart';
import '../../worlds/anime_world.dart';
import '../../worlds/worlds.dart';
import 'quote_controller.dart';
import 'widgets/idle_loop.dart';
import 'widgets/ink_reveal.dart';
import 'widgets/new_quote_button.dart';
import 'widgets/quote_page.dart';
import 'widgets/world_background.dart';

/// One quote on screen. [serial] tells apart two showings of the same quote.
typedef _Showing = ({int serial, Quote quote, AnimeWorld world});

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key, required this.controller});

  final QuoteController controller;

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen>
    with SingleTickerProviderStateMixin {
  late final _transition = AnimationController(
    vsync: this,
    // Reduced motion is handled here, not by Flutter speeding everything up.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_onStatus);
  late final _flood = _transition.drive(CurveTween(curve: AppMotion.flood))
    ..addListener(_dropHidden);

  final _screenKey = GlobalKey();
  final _buttonKey = GlobalKey();

  _Showing? _current;
  _Showing? _previous;

  /// How far the previous quote had got when it was replaced.
  double _previousReveal = 1;

  /// Whether this transition is the plain cross-fade.
  bool _crossFading = false;

  /// Where the ink starts; null is the centre of the screen.
  Offset? _inkOrigin;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_showQuote);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Already loaded before this screen was built.
    if (_current == null && widget.controller.quote != null) _showQuote();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_showQuote);
    _transition.dispose();
    super.dispose();
  }

  void _showQuote() {
    final quote = widget.controller.quote!;
    setState(() {
      _previous = _current;
      _previousReveal = _crossFading ? 1 : _transition.value;
      _crossFading = MediaQuery.disableAnimationsOf(context);
      _inkOrigin = _previous == null ? null : _buttonCenter();
      _current = (
        serial: (_previous?.serial ?? 0) + 1,
        quote: quote,
        world: worldFor(quote.anime),
      );
    });
    _transition
      ..duration = _crossFading ? AppMotion.crossFade : AppMotion.transition
      ..forward(from: 0);
  }

  /// The old world is not drawn any more once the new one covers it.
  void _dropHidden() {
    if (_previous != null && !_crossFading && _flood.value == 1) {
      setState(() => _previous = null);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted && _previous != null) {
      setState(() => _previous = null);
    }
  }

  void _onNewQuote() {
    if (_transition.isAnimating && _transition.value < AppMotion.tapUnlock) {
      return;
    }
    HapticFeedback.lightImpact();
    AppSound.tap.play();
    widget.controller.next();
  }

  Offset? _buttonCenter() {
    final screen = _screenKey.currentContext?.findRenderObject() as RenderBox?;
    final button = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (screen == null || button == null) return null;
    return button.localToGlobal(
      button.size.center(Offset.zero),
      ancestor: screen,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    // Same colour as the splash, for the moment before quotes load.
    if (current == null) return const ColoredBox(color: brandInk);
    return IdleLoop(
      builder: (context, idle) => _screen(current, _previous, idle),
    );
  }

  Widget _screen(_Showing current, _Showing? previous, Animation<double> idle) {
    final background = WorldBackground(
      world: current.world,
      entrance: _crossFading ? kAlwaysCompleteAnimation : _transition,
      idle: idle,
      quiet: QuotePage.quietZone(context, current.quote),
    );
    final screen = Scaffold(
      backgroundColor: brandInk,
      body: Stack(
        key: _screenKey,
        fit: StackFit.expand,
        children: [
          if (previous != null)
            RepaintBoundary(
              child: WorldBackground(
                world: previous.world,
                entrance: AlwaysStoppedAnimation(_previousReveal),
                idle: idle,
                quiet: QuotePage.quietZone(context, previous.quote),
              ),
            ),
          if (_crossFading)
            FadeTransition(opacity: _transition, child: background)
          else
            InkReveal(
              progress: _flood,
              origin: _inkOrigin,
              seed: current.serial,
              rimColor: current.world.accent,
              child: background,
            ),
          SafeArea(child: _content(current, previous)),
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _flood,
      child: screen,
      builder: (context, child) {
        // System icons switch once the ink is most of the way up.
        final world = _flood.value > 0.7 ? current.world : previous?.world;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: _overlayStyle(world?.brightness ?? Brightness.dark),
          child: child!,
        );
      },
    );
  }

  Widget _content(_Showing current, _Showing? previous) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (previous != null) _leaving(previous),
                    FadeTransition(
                      key: ValueKey(current.serial),
                      opacity: _crossFading
                          ? _transition
                          : kAlwaysCompleteAnimation,
                      child: _Kick(
                        enabled: current.world.kick && !_crossFading,
                        animation: _transition,
                        child: QuotePage(
                          quote: current.quote,
                          world: current.world,
                          reveal: _crossFading
                              ? kAlwaysCompleteAnimation
                              : _transition,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _button(current.world, previous?.world),
            ],
          ),
        ),
      ),
    );
  }

  /// The old quote fades and lifts away.
  Widget _leaving(_Showing previous) {
    return AnimatedBuilder(
      key: ValueKey(previous.serial),
      animation: _transition,
      builder: (context, child) {
        final t = _crossFading
            ? _transition.value
            : AppMotion.oldTextOut.transform(_transition.value);
        final lift = _crossFading ? 0.0 : AppMotion.oldTextLift * t;
        return Visibility(
          visible: t < 1,
          child: Opacity(
            opacity: 1 - t,
            child: Transform.translate(offset: Offset(0, -lift), child: child),
          ),
        );
      },
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: QuotePage(
            quote: previous.quote,
            world: previous.world,
            reveal: AlwaysStoppedAnimation(_previousReveal),
          ),
        ),
      ),
    );
  }

  /// Without a previous world the button fades in as the ink reaches it.
  Widget _button(AnimeWorld world, AnimeWorld? previous) {
    final from = previous ?? world;
    return AnimatedBuilder(
      animation: _transition,
      builder: (context, _) {
        final t = AppMotion.buttonColour.transform(_transition.value);
        return Opacity(
          opacity: _current!.serial == 1
              ? AppMotion.title.transform(_transition.value)
              : 1,
          child: NewQuoteButton(
            key: _buttonKey,
            background: Color.lerp(from.accent, world.accent, t)!,
            foreground: Color.lerp(from.onAccent, world.onAccent, t)!,
            onPressed: _onNewQuote,
          ),
        );
      },
    );
  }

  SystemUiOverlayStyle _overlayStyle(Brightness background) {
    final icons = background == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: background,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
    );
  }
}

/// Jolts [child] once as the punch lands.
class _Kick extends StatelessWidget {
  const _Kick({
    required this.enabled,
    required this.animation,
    required this.child,
  });

  final bool enabled;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = AppMotion.kick.transform(animation.value);
        final push = AppMotion.kickDistance * sin(t * 3 * pi) * (1 - t);
        return Transform.translate(offset: Offset(push, push), child: child);
      },
      child: child,
    );
  }
}
