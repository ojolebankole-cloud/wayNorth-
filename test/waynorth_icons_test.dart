import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/core/waynorth_icons.dart';

void main() {
  test('WAY/NORTH icon catalog exposes the Phosphor regular and fill states', () {
    expect(WayNorthIcons.sun, isA<IconData>());
    expect(WayNorthIcons.heart, isA<IconData>());
    expect(WayNorthIcons.heartFill, isA<IconData>());
    expect(WayNorthIcons.selected(WayNorthIcons.heart), WayNorthIcons.heartFill);
    expect(WayNorthIcons.selected(WayNorthIcons.sun), WayNorthIcons.sun);
  });

  testWidgets('WayNorthIcon applies shared defaults and semantic labels', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: WayNorthIcon(
          WayNorthIcons.bookOpen,
          semanticLabel: 'Open Scripture',
        ),
      ),
    ));

    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, WayNorthIcons.bookOpen);
    expect(icon.size, WayNorthIconTokens.standard);
    expect(icon.semanticLabel, 'Open Scripture');
  });

  testWidgets('WayNorthAnimatedIcon renders immediately when motion is reduced', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: WayNorthAnimatedIcon(
          icon: WayNorthIcons.heartFill,
          stateKey: true,
          size: 18,
          reducedMotion: true,
        ),
      ),
    ));
    expect(find.byType(Icon), findsOneWidget);
    expect(tester.widget<Icon>(find.byType(Icon)).icon, WayNorthIcons.heartFill);
  });
}
