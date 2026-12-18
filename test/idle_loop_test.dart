import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/features/quote/widgets/idle_loop.dart';

void main() {
  late Animation<double> loop;

  Future<void> pumpLoop(WidgetTester tester, {bool reduceMotion = false}) =>
      tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: IdleLoop(
            builder: (_, animation) {
              loop = animation;
              return const SizedBox();
            },
          ),
        ),
      );

  testWidgets('pauses in the background and carries on after', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pumpLoop(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(loop.value, greaterThan(0));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    final paused = loop.value;
    await tester.pump(const Duration(seconds: 3));
    expect(loop.value, paused);
    expect(tester.binding.hasScheduledFrame, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(loop.value, moreOrLessEquals(paused, epsilon: 0.01));
    await tester.pump(const Duration(seconds: 1));
    expect(loop.value, greaterThan(paused));
  });

  testWidgets('stands still with reduced motion, also when switched on later', (
    tester,
  ) async {
    await pumpLoop(tester);
    await tester.pump(const Duration(seconds: 2));
    await pumpLoop(tester, reduceMotion: true);
    expect(loop.value, 0);
    await tester.pump(const Duration(seconds: 2));
    expect(loop.value, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
