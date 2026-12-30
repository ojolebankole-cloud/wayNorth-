import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'dart:ui' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/main.dart';
import 'package:waynorth_home_experience/core/waynorth_icons.dart';

Future<void> _pumpDashboard(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'waynorth_onboarding_welcome_completed_v1': true,
  });
  await tester.pumpWidget(const WayNorthApp());
  await tester.pump();

  // The unified launch experience is ready without a splash-to-welcome route.
  await tester.pump(const Duration(milliseconds: 1700));
  await tester.pump(const Duration(milliseconds: 900));

  // Enter the real dashboard directly from the launch experience.
  await tester.tap(find.text('Skip'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets('WAY/NORTH home screen renders its main mobile dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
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

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.text('Stay close to the Word.'), findsOneWidget);
    final canvas = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('desktop_canvas_atmosphere')),
    );
    expect(canvas.decoration, isA<BoxDecoration>());
    expect((canvas.decoration as BoxDecoration).gradient, isA<LinearGradient>());
    expect(find.text('TODAY’S STUDY'), findsOneWidget);
    expect(find.text('RECENT DISCOVERY'), findsOneWidget);
    expect(find.text('YOUR BIBLICAL COMPANION'), findsOneWidget);
    expect(find.text('HOME'), findsOneWidget);
  });


  testWidgets('Recent Discovery is a light card with a prominent contained wave',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('recent_discovery_surface')),
        findsOneWidget);
    expect(find.text('RECENT DISCOVERY'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('recent_discovery_passage_');
      }),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('recent_discovery_progress_');
      }),
      findsOneWidget,
    );

    final card = tester.widget<Container>(
      find.byKey(const ValueKey('recent_discovery_card_background')),
    );
    final decoration = card.decoration as BoxDecoration;
    expect(decoration.gradient, isNotNull,
        reason: 'Recent Discovery should use the new light gradient surface.');
    expect(decoration.border, isNotNull,
        reason: 'The light card should retain a fine defining border.');

    final wave = find.byKey(const ValueKey('recent_discovery_lottie'));
    expect(wave, findsOneWidget);
    expect(tester.getSize(wave).width, greaterThan(100),
        reason: 'The Lottie accent should be substantially larger than before.');
    expect(tester.getSize(wave).height, greaterThan(70));
    final cardRect = tester.getRect(
      find.byKey(const ValueKey('recent_discovery_surface')),
    );
    final waveRect = tester.getRect(wave);
    expect(waveRect.left, greaterThanOrEqualTo(cardRect.left));
    expect(waveRect.top, greaterThanOrEqualTo(cardRect.top));
    expect(waveRect.right, lessThanOrEqualTo(cardRect.right));
    expect(waveRect.bottom, lessThanOrEqualTo(cardRect.bottom));
    expect(
      find.byKey(const ValueKey('topbar_accent_lottie')),
      findsOneWidget,
      reason: 'The branded church animation must use the shared accent-aware Lottie path.',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Creation at a Glance uses the WAY/NORTH accent gradient and visible globe',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    final surface = tester.widget<Container>(
      find.byKey(const ValueKey('creation_glance_gradient_surface')),
    );
    final decoration = surface.decoration as BoxDecoration;
    expect(decoration.gradient, isA<LinearGradient>());
    final gradient = decoration.gradient as LinearGradient;
    expect(gradient.colors, contains(const Color(0xFFE8C8B2)));
    expect(gradient.colors, contains(const Color(0xFFD8B394)));
    expect(find.byKey(const ValueKey('creation_globe_image')), findsOneWidget);
    expect(find.text('CREATION AT A GLANCE'), findsOneWidget);
    expect(find.text('The world,'), findsOneWidget);
    expect(find.text('beautifully made.'), findsOneWidget);
    expect(find.text('7 continents'), findsOneWidget);
    expect(find.text('5 oceans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop composition adapts without layout overflow',
      (tester) async {
    const sizes = [
      Size(1024, 768),
      Size(1280, 720),
      Size(1366, 768),
      Size(1440, 900),
      Size(1600, 900),
      Size(1920, 1080),
    ];

    tester.view.physicalSize = sizes.first;
    tester.view.devicePixelRatio = 1;
    await _pumpDashboard(tester);

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('Stay close to the Word.'), findsOneWidget);
      expect(find.text('YOUR BIBLICAL COMPANION'), findsOneWidget);
      final discoveryCard = tester.getRect(
        find.byKey(const ValueKey('recent_discovery_surface')),
      );
      final discoveryWave = tester.getRect(
        find.byKey(const ValueKey('recent_discovery_lottie')),
      );
      expect(
        discoveryWave.left,
        greaterThanOrEqualTo(discoveryCard.left),
        reason: 'Recent Discovery artwork must stay inside its card at $size.',
      );
      expect(
        discoveryWave.right,
        lessThanOrEqualTo(discoveryCard.right),
        reason: 'Recent Discovery artwork must not extend past the card at $size.',
      );
      expect(
        discoveryWave.bottom,
        lessThanOrEqualTo(discoveryCard.bottom),
        reason: 'Recent Discovery artwork must not overflow vertically at $size.',
      );
      final portrait = tester.getRect(
        find.byKey(const ValueKey('companion_portrait_anchor')),
      );
      final waveformCards = tester.getRect(
        find.byKey(const ValueKey('companion_waveform_cards')),
      );
      expect(
        portrait.bottom,
        lessThanOrEqualTo(waveformCards.top),
        reason: 'Companion waveform cards must remain below the portrait at $size.',
      );
      final layoutException = tester.takeException();
      if (layoutException != null) {
        debugDumpRenderTree();
      }
      expect(layoutException, isNull,
          reason: 'Desktop layout overflowed at $size');
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('desktop greeting scrolls with dashboard while app header stays fixed',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));

    final welcome = find.byKey(
      const ValueKey('desktop_welcome_background_strip'),
    );
    final scrollContent = find.byKey(
      const ValueKey('desktop_dashboard_scroll_content'),
    );
    final fixedHeader = find.byKey(
      const ValueKey('desktop_fixed_application_header'),
    );
    final strip = tester.widget<Container>(welcome);
    expect(strip.decoration, isNull,
        reason: 'The greeting/weather strip must not have a card surface.');
    expect(
      find.ancestor(of: welcome, matching: scrollContent),
      findsOneWidget,
      reason: 'Greeting, date, location and weather must scroll with dashboard content.',
    );
    expect(
      find.ancestor(of: fixedHeader, matching: scrollContent),
      findsNothing,
      reason: 'The branded application header must remain outside dashboard scrolling.',
    );
    final headerTopBeforeScroll = tester.getTopLeft(fixedHeader).dy;
    final welcomeTopBeforeScroll = tester.getTopLeft(welcome).dy;
    await tester.drag(scrollContent, const Offset(0, -180));
    await tester.pump(const Duration(milliseconds: 260));
    expect(
      tester.getTopLeft(fixedHeader).dy,
      closeTo(headerTopBeforeScroll, .5),
      reason: 'The WAY/NORTH app header must remain stationary while scrolling.',
    );
    expect(
      tester.getTopLeft(welcome).dy,
      lessThan(welcomeTopBeforeScroll),
      reason: 'The greeting and live context must move with dashboard content.',
    );
    expect(find.textContaining('welcome back'), findsOneWidget);
    expect(find.textContaining('Your quiet space to explore the Word'),
        findsOneWidget);
    expect(find.byTooltip('Refresh location and weather'), findsOneWidget);
    expect(find.byIcon(WayNorthIcons.mapPin), findsOneWidget);
    expect(find.textContaining('LOCAL TIME'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop Scripture study card keeps its full reading hierarchy',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('desktop_scripture_study_surface')),
        findsOneWidget);
    expect(find.text('CURRENT PASSAGE'), findsOneWidget);
    expect(find.text('READING TIME'), findsOneWidget);
    expect(find.text('READING STATUS'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('daily_objective_percentage_');
      }),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('scripture_study_waveform')),
        findsOneWidget);
    expect(find.byTooltip('Continue reading'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsWidgets);
    expect(tester.takeException(), isNull,
        reason: 'The Scripture study surface should fit without overflow.');
  });

  testWidgets('Biblical Companion uses a portrait-led profile composition',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('YOUR BIBLICAL COMPANION'), findsOneWidget);
    expect(find.text('Adam'), findsOneWidget);
    expect(find.byKey(const ValueKey('companion_portrait_anchor')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('companion_waveform_cards')),
        findsOneWidget);
    final portraitRect = tester.getRect(
      find.byKey(const ValueKey('companion_portrait_anchor')),
    );
    final waveformRect = tester.getRect(
      find.byKey(const ValueKey('companion_waveform_cards')),
    );
    expect(
      portraitRect.bottom,
      lessThanOrEqualTo(waveformRect.top),
      reason: 'The waveform cards must begin below the companion portrait.',
    );
    expect(find.text('SCRIPTURE THREAD'), findsOneWidget);
    expect(find.text('A life remembered in Scripture'), findsOneWidget);
    expect(find.text('PORTRAIT RECORDS'), findsOneWidget);
    expect(find.text('BOOKS IN THE BIBLE'), findsOneWidget);
    expect(find.text('COMPANION SELECTED'), findsOneWidget);
    expect(find.text('LIFE & LEGACY'), findsOneWidget);
    expect(find.text('A STORY WORTH KNOWING'), findsOneWidget);
    expect(tester.takeException(), isNull,
        reason: 'The portrait-led companion composition should fit without layout errors.');
  });

  testWidgets('desktop navigation is a translucent curved five-control dome',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('desktop_navigation_dome')), findsOneWidget);
    for (final destination in ['Journey', 'Bible', 'Home', 'People', 'Profile']) {
      expect(find.byTooltip(destination), findsOneWidget,
          reason: '$destination must remain available in the desktop dock.');
    }
    expect(find.text('HOME'), findsOneWidget,
        reason: 'The selected centre destination should be clearly labelled.');
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop renders the reference-style main and paired companion dot waves',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('scripture_study_waveform')), findsOneWidget);
    expect(find.byKey(const ValueKey('companion_legacy_waveform_primary')), findsOneWidget);
    expect(find.byKey(const ValueKey('companion_legacy_waveform_secondary')), findsOneWidget);
    expect(tester.takeException(), isNull,
        reason: 'All reference-style dot-matrix waveforms should render without layout errors.');
  });

  testWidgets('desktop Scripture search opens a blurred search layer and filters passages',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDashboard(tester);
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

    await _pumpDashboard(tester);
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
