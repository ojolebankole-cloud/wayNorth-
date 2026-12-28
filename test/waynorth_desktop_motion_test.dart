import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/core/motion/waynorth_motion.dart';
import 'package:waynorth_home_experience/widgets/waynorth_desktop_motion.dart';

void main() {
  group('WAY/NORTH desktop motion foundation', () {
    test('uses short interaction timing and a slower entrance hierarchy', () {
      expect(WayNorthMotion.instant.inMilliseconds, lessThan(150));
      expect(WayNorthMotion.interaction.inMilliseconds, lessThan(300));
      expect(WayNorthMotion.entrance.inMilliseconds,
          greaterThan(WayNorthMotion.interaction.inMilliseconds));
      expect(WayNorthMotion.hero.inMilliseconds,
          greaterThan(WayNorthMotion.entrance.inMilliseconds));
    });

    testWidgets('desktop reveal respects reduced-motion preference',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const Scaffold(
              body: WayNorthDesktopReveal(child: Text('Desktop content')),
            ),
          ),
        ),
      );

      expect(find.text('Desktop content'), findsOneWidget);
      expect(find.byType(Opacity), findsNothing);
      expect(
        find.descendant(
          of: find.byType(WayNorthDesktopReveal),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    });

    testWidgets('desktop reveal settles to its child after the entrance',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WayNorthDesktopReveal(child: Text('Desktop content')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Desktop content'), findsOneWidget);
      expect(tester.getSize(find.text('Desktop content')).isEmpty, isFalse);
    });
  });
}
