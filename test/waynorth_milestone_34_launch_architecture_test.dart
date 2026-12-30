import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waynorth_home_experience/launch/waynorth_launch_experience.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch uses one launch surface and the introductory copy', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        home: WayNorthLaunchExperience(dashboardBuilder: (_) => const Text('Dashboard')),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('A PLACE TO BEGIN'), findsOneWidget);
    expect(find.text('Make room for what matters.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });

  testWidgets('returning launch shows Welcome Back instead of first-run messages', (tester) async {
    SharedPreferences.setMockInitialValues({
      'waynorth_onboarding_welcome_completed_v1': true,
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        home: WayNorthLaunchExperience(dashboardBuilder: (_) => const Text('Dashboard')),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('WELCOME BACK'), findsOneWidget);
    expect(find.text('Good to have you here.'), findsOneWidget);
    expect(find.text('A PLACE TO BEGIN'), findsNothing);
  });

  testWidgets('Skip enters dashboard and records launch completion', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        home: WayNorthLaunchExperience(dashboardBuilder: (_) => const Text('Dashboard')),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('waynorth_onboarding_welcome_completed_v1'), true);
  });
}
