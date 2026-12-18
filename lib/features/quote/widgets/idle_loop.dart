import 'package:flutter/material.dart';

import '../../../core/app_motion.dart';

/// Drives a world's slow background motion, looping from 0 to 1.
///
/// Stands still while the app is not in front, and always at 0 when the
/// system asks for less motion.
class IdleLoop extends StatefulWidget {
  const IdleLoop({super.key, required this.builder});

  final Widget Function(BuildContext context, Animation<double> loop) builder;

  @override
  State<IdleLoop> createState() => _IdleLoopState();
}

class _IdleLoopState extends State<IdleLoop>
    with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(
    vsync: this,
    duration: AppMotion.idleLoop,
  );
  late final AppLifecycleListener _lifecycle;
  bool _reduceMotion = false;
  bool _inFront = true;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _inFront = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _inFront = state == AppLifecycleState.resumed;
        _update();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _update();
  }

  void _update() {
    if (_reduceMotion) {
      _loop.value = 0;
    } else if (!_inFront) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      // Carries on from where it stopped.
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _loop);
}
