import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/launch/waynorth_animated_logo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('official SVG artwork loads and settles in reduced-motion mode', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const MaterialApp(
          home: Scaffold(body: Center(child: WayNorthAnimatedLogo())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(WayNorthAnimatedLogo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
