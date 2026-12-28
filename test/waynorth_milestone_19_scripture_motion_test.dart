import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/daily_scripture/desktop_scripture_motion.dart';

void main() {
  test('composition motion maps to restrained directional treatments', () {
    expect(DesktopScriptureMotion.offsetFor('line-rise'), const Offset(0, .075));
    expect(DesktopScriptureMotion.offsetFor('cover-slide'), const Offset(.055, 0));
    expect(DesktopScriptureMotion.durationFor('depth-parallax'),
        const Duration(milliseconds: 1050));
  });

  testWidgets('desktop Scripture reveal animates its content', (tester) async {
    await tester.view.setPhysicalSize(const Size(1440, 900));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: DesktopScriptureReveal(
            motion: 'line-rise',
            child: Text('Be still'),
          ),
        ),
      ),
    ));

    expect(find.text('Be still'), findsOneWidget);
    expect(find.byType(Opacity), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, closeTo(1, .001));
  });

  testWidgets('mobile Scripture reveal remains static', (tester) async {
    await tester.view.setPhysicalSize(const Size(430, 900));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: DesktopScriptureReveal(
            motion: 'line-rise',
            child: Text('Be still'),
          ),
        ),
      ),
    ));

    expect(find.text('Be still'), findsOneWidget);
    expect(find.byType(Opacity), findsNothing);
  });
}
