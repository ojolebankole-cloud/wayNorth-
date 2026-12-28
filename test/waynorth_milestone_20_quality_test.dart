import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/core/motion/waynorth_motion.dart';
import 'package:waynorth_home_experience/widgets/waynorth_desktop_motion.dart';

void main() {
  group('Milestone 20 desktop quality guardrails', () {
    test('motion timings remain restrained and hierarchical', () {
      expect(WayNorthMotion.instant.inMilliseconds, lessThan(150));
      expect(WayNorthMotion.fast.inMilliseconds, lessThan(220));
      expect(WayNorthMotion.interaction.inMilliseconds, lessThan(300));
      expect(WayNorthMotion.surface, greaterThan(WayNorthMotion.interaction));
      expect(WayNorthMotion.entrance, greaterThan(WayNorthMotion.surface));
      expect(WayNorthMotion.ambientCycle.inSeconds, greaterThanOrEqualTo(20));
    });

    testWidgets('hover feedback becomes static when reduced motion is enabled',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const Scaffold(
              body: WayNorthDesktopHover(child: Text('Hover target')),
            ),
          ),
        ),
      );

      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scale.scale, 1);
      expect(find.text('Hover target'), findsOneWidget);
    });

    testWidgets('press feedback preserves child content and hit target',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WayNorthDesktopPressFeedback(
              child: GestureDetector(
                onTap: () => taps++,
                child: const SizedBox(
                  width: 120,
                  height: 48,
                  child: Center(child: Text('Continue')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Continue'));
      expect(taps, 1);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('ambient layer keeps the underlying interface available',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WayNorthDesktopAtmosphere(
              child: Center(child: Text('WAY/NORTH')),
            ),
          ),
        ),
      );

      expect(find.text('WAY/NORTH'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(WayNorthDesktopAtmosphere),
          matching: find.byType(IgnorePointer),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(WayNorthDesktopAtmosphere),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
    });
  });
}
