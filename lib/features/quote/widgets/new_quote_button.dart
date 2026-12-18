import 'package:flutter/material.dart';

import '../../../core/app_motion.dart';
import '../../../core/app_spacing.dart';
import '../../../core/app_text.dart';

class NewQuoteButton extends StatefulWidget {
  const NewQuoteButton({
    super.key,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  State<NewQuoteButton> createState() => _NewQuoteButtonState();
}

class _NewQuoteButtonState extends State<NewQuoteButton> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder(
      valueListenable: _states,
      builder: (context, states, child) => AnimatedScale(
        scale: !reduceMotion && states.contains(WidgetState.pressed)
            ? AppMotion.pressScale
            : 1,
        duration: AppMotion.press,
        child: child,
      ),
      child: FilledButton(
        onPressed: widget.onPressed,
        statesController: _states,
        style: FilledButton.styleFrom(
          backgroundColor: widget.background,
          foregroundColor: widget.foreground,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          textStyle: AppText.button,
          // The screen plays its own tap sound.
          enableFeedback: false,
          // The transition already animates the colours.
          animationDuration: Duration.zero,
          splashFactory: NoSplash.splashFactory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
          ),
        ),
        child: const Text('New Quote'),
      ),
    );
  }
}
