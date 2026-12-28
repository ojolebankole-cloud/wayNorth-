import 'package:flutter/material.dart' show TextField;
import 'dart:ui' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/main.dart';

void main() {
  testWidgets('WAY/NORTH home screen renders its main mobile dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WayNorthApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.text('49'), findsOneWidget);
    expect(find.text('Biblical people represented'), findsOneWidget);
  });
  testWidgets('WAY/NORTH desktop dashboard renders layered reference surfaces',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WayNorthApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.text('Stay close to the Word.'), findsOneWidget);
    expect(find.text('TODAY’S STUDY'), findsOneWidget);
    expect(find.text('RECENT DISCOVERY'), findsOneWidget);
    expect(find.text('YOUR BIBLICAL COMPANION'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('desktop Scripture search opens a blurred search layer and filters passages',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WayNorthApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Search Scripture').first);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('EXPLORE THE WORD'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'love');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('John 3:16'), findsOneWidget);
  });

  testWidgets('desktop command menu opens from the premium more button',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WayNorthApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('WAY/NORTH menu'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('A little more to explore'), findsOneWidget);
    expect(find.text('Reading rhythm'), findsOneWidget);
    expect(find.text('Appearance & ambience'), findsOneWidget);
  });

}

// The Windows desktop reference layout is a separate responsive composition.
// Keep this smoke test alongside the existing mobile regression test.
