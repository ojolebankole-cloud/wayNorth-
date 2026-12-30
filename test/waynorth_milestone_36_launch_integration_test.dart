import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waynorth_home_experience/launch/waynorth_animated_logo.dart';
import 'package:waynorth_home_experience/launch/waynorth_launch_experience.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpLaunch(
    WidgetTester tester, {
    bool returning = false,
    Brightness brightness = Brightness.light,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      if (returning) 'waynorth_onboarding_welcome_completed_v1': true,
    });
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          disableAnimations: true,
          padding: EdgeInsets.only(top: 28, bottom: 24),
          viewPadding: EdgeInsets.only(top: 28, bottom: 24),
        ),
        child: MaterialApp(
          theme: ThemeData(
            brightness: brightness,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFC6A490),
              brightness: brightness,
            ).copyWith(primary: const Color(0xFFC6A490)),
            fontFamily: 'Manrope',
          ),
          home: WayNorthLaunchExperience(
            dashboardBuilder: (_) => const Text('Dashboard'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('launch is edge-to-edge with transparent status bar', (tester) async {
    await pumpLaunch(tester);
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
    );
    expect(region.value.statusBarColor, Colors.transparent);
    expect(region.value.statusBarIconBrightness, Brightness.dark);
    expect(find.byKey(const ValueKey('waynorth_welcome_card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark appearance uses light status icons and the dark surface', (tester) async {
    await pumpLaunch(tester, brightness: Brightness.dark);
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
    );
    expect(region.value.statusBarIconBrightness, Brightness.light);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xFF171513));
  });

  testWidgets('returning user sees only the Welcome Back message', (tester) async {
    await pumpLaunch(tester, returning: true);
    expect(find.text('WELCOME BACK'), findsOneWidget);
    expect(find.text('A PLACE TO BEGIN'), findsNothing);
    expect(find.text('Enter WAY/NORTH'), findsOneWidget);
  });

  testWidgets('first-time user can advance all three messages and enter', (tester) async {
    await pumpLaunch(tester);
    expect(find.text('A PLACE TO BEGIN'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('EXPLORE WITH PURPOSE'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('GROW AT YOUR OWN PACE'), findsOneWidget);
    await tester.tap(find.text('Enter WAY/NORTH'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('welcome card remains within compact and standard phone layouts', (tester) async {
    for (final size in [const Size(320, 640), const Size(360, 740), const Size(430, 932)]) {
      await pumpLaunch(tester, size: size);
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byKey(const ValueKey('waynorth_welcome_card')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Layout failed at $size');
    }
  });

  testWidgets('new launch welcome contains no legacy loading gauge', (tester) async {
    await pumpLaunch(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byKey(const ValueKey('waynorth_welcome_card')), findsOneWidget);
  });

  testWidgets('card logo is a static white treatment, not a second entrance', (tester) async {
    await pumpLaunch(tester);
    final logos = tester.widgetList<WayNorthAnimatedLogo>(find.byType(WayNorthAnimatedLogo));
    expect(logos.length, 2);
    expect(logos.any((logo) => !logo.animate), isTrue);
  });
}
