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

    expect(find.text('183'), findsOneWidget);
    expect(find.text('Biblical characters to explore'), findsOneWidget);
  });
}
