import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/widgets/waynorth_desktop_motion.dart';

void main() {
  group('Milestone 17 desktop dashboard motion', () {
    testWidgets('dashboard hover primitive renders its child unchanged',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: WayNorthDesktopHover(
                child: Text('Insight panel'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Insight panel'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(WayNorthDesktopHover),
          matching: find.byType(MouseRegion),
        ),
        findsOneWidget,
      );
    });

    testWidgets('reduced motion keeps hover surface stable', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: WayNorthDesktopHover(
                  child: Text('Stable insight panel'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Stable insight panel'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  });
}
