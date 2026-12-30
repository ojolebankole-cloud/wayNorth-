import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/main.dart';

Future<void> _enterDashboard(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  SharedPreferences.setMockInitialValues({
    'waynorth_onboarding_welcome_completed_v1': true,
  });
  await tester.pumpWidget(const WayNorthApp());
  await tester.pump();

  // Allow the logo splash and its transition to finish.
  await tester.pump(const Duration(milliseconds: 4300));
  await tester.pump(const Duration(milliseconds: 650));

  await tester.tap(find.text('Skip'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('Milestone 23.1 desktop navigation blurs the live dashboard backdrop',
      (tester) async {
    await _enterDashboard(tester, const Size(1440, 900));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final material = find.byKey(
      const ValueKey('desktop_navigation_glass_material'),
    );
    expect(material, findsOneWidget);
    expect(
      find.byType(BackdropGroup),
      findsOneWidget,
      reason: 'Desktop glass surfaces should share one scoped backdrop group.',
    );

    final blur = tester.widget<BackdropFilter>(
      find.descendant(of: material, matching: find.byType(BackdropFilter)),
    );
    expect(blur.filter, isA<ui.ImageFilter>());
    expect(blur.filter.toString(), isNotEmpty);
    expect(find.byKey(const ValueKey('desktop_navigation_dome')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Milestone 23.2 companion cards and controls use clipped frosted layers',
      (tester) async {
    await _enterDashboard(tester, const Size(1440, 900));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final composition = find.byKey(
      const ValueKey('companion_glass_composition'),
    );
    expect(composition, findsOneWidget);

    final frostedLayers = find.descendant(
      of: composition,
      matching: find.byType(BackdropFilter),
    );
    expect(
      frostedLayers,
      findsAtLeastNWidgets(7),
      reason: 'Companion waveform, story, metric and metadata surfaces should '
          'use actual clipped backdrop blur rather than opaque white fills.',
    );
    expect(find.text('LIFE & LEGACY'), findsOneWidget);
    expect(find.text('SCRIPTURE THREAD'), findsOneWidget);
    expect(find.text('A STORY WORTH KNOWING'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Milestone 23 desktop glass dock does not replace mobile navigation',
      (tester) async {
    await _enterDashboard(tester, const Size(430, 932));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    expect(find.byKey(const ValueKey('desktop_navigation_dome')), findsNothing);
    expect(find.byKey(const ValueKey('desktop_navigation_glass_material')), findsNothing);
    expect(find.byType(BackdropGroup), findsNothing,
        reason: 'The desktop glass backdrop group must not wrap the native mobile tree.');
    expect(tester.takeException(), isNull);
  });
}
