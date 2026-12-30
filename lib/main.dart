import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'core/waynorth_icons.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'daily_scripture/daily_scripture_status_screen.dart';
import 'daily_scripture/daily_scripture_hero.dart';
import 'core/motion/waynorth_motion.dart';
import 'core/motion/waynorth_desktop_transitions.dart';
import 'widgets/waynorth_desktop_motion.dart';
import 'launch/waynorth_launch_experience.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Use Android's edge-to-edge system UI so the app surface can paint behind
  // the transparent status bar, matching the native ChatGPT-style layout.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const WayNorthApp());
}

const Color ink = Color(0xFF795D50); // Deep Taupe — replaces near-black UI ink
const Color grey = Color(0xFF858585);
const Color pale = Color(0xFFF4F4F3);
const Color champagneRoseGold = Color(0xFFC6A490);
const Color softMetallicGold = Color(0xFFD8B394);
const Color lightChampagne = Color(0xFFE8C8B2);
const Color warmBronze = Color(0xFFA9826E);
const Color deepTaupe = Color(0xFF795D50);
const Color champagneRoseGoldTint = Color(0xFFF3E8E1);
const Color green = Color(0xFF69C879);
const Color white = Colors.white;
const String avatarRoot = 'assets/images/WAYNORTH_Bible_Avatar_Library/';

/// Shared optical and elevation tokens for WAY/NORTH's desktop glass system.
/// Navigation uses the stronger floating treatment; companion surfaces use
/// the quieter content treatment while sharing the same edge, tint and light.
abstract final class _NorthGlassTokens {
  static const double surfaceBlur = 18;
  static const double navigationBlur = 22;
  static const double microBlur = 12;
  static const double maxSurfaceTintOpacity = .68;
  static const double surfaceFillTop = .30;
  static const double surfaceFillBottom = .20;
  static const double edgeOpacity = .72;
  static const double innerEdgeOpacity = .20;
  static const double surfaceShadowOpacity = .065;
  static const double navigationShadowOpacity = .17;
  static const double defaultRadius = 22;
  static const Color coolHighlight = Color(0xFFFFFFFF);
  static const Color rimHighlight = Color(0xBFFFFFFF);
  static const Color softHighlight = Color(0xAFFFFFFF);
  static const Color warmRefraction = Color(0xFFE9E2DD);
}

class WayNorthApp extends StatelessWidget {
  const WayNorthApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WAY/NORTH',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pale,
      colorScheme: ColorScheme.fromSeed(
        seedColor: champagneRoseGold,
        surface: pale,
      ).copyWith(primary: champagneRoseGold),
      fontFamily: 'Manrope',
    ),
    darkTheme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF171513),
      colorScheme: ColorScheme.fromSeed(
        seedColor: champagneRoseGold,
        brightness: Brightness.dark,
        surface: const Color(0xFF211E1B),
      ).copyWith(primary: champagneRoseGold),
      fontFamily: 'Manrope',
    ),
    themeMode: ThemeMode.system,
    home: WayNorthLaunchExperience(dashboardBuilder: (_) => const WayNorthHome()),
  );
}

/// Builds an accent-aware Lottie animation using the active Material theme.
/// All authored vector fills are delegated at runtime, so changing the app's
/// ColorScheme.primary updates both dashboard animations without editing JSON.
Widget _accentLottieAsset(
  String asset, {
  required Color accent,
  BoxFit fit = BoxFit.contain,
  Alignment alignment = Alignment.center,
  bool repeat = true,
  bool animate = true,
  Key? key,
}) => Lottie.asset(
  asset,
  key: key,
  fit: fit,
  alignment: alignment,
  repeat: repeat,
  animate: animate,
  delegates: LottieDelegates(
    values: [
      ValueDelegate.color(
        const ['**', '**', 'Fill 1'],
        value: accent,
      ),
    ],
  ),
);

class BiblicalCharacter {
  final String name, role, path, age, ageReference, testament;
  const BiblicalCharacter({
    required this.name, required this.role, required this.path,
    required this.age, required this.ageReference, required this.testament,
  });
  factory BiblicalCharacter.fromJson(Map<String,dynamic> j) => BiblicalCharacter(
    name: j['name'] ?? '', role: j['role'] ?? '', path: j['path'] ?? '',
    age: j['age'] ?? 'Not recorded in Scripture',
    ageReference: j['ageReference'] ?? '', testament: j['testament'] ?? '',
  );
  String get ageLine => age == 'Not recorded in Scripture'
      ? 'Age not recorded in Scripture'
      : 'Lifespan: $age${ageReference.isNotEmpty ? ' · $ageReference' : ''}';
}

class WayNorthHome extends StatefulWidget {
  const WayNorthHome({super.key});
  @override
  State<WayNorthHome> createState() => _WayNorthHomeState();
}

class _WayNorthHomeState extends State<WayNorthHome> with TickerProviderStateMixin {
  List<BiblicalCharacter> _characters = [];
  int _selectedCharacter = 0;
  int _desktopNav = 2;
  int _mobileNav = 1;
  late final AnimationController _roll = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 680));
  late final AnimationController _portrait = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 850));
  late final AnimationController _ambient = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 5200))..repeat();
  late final AnimationController _portraitInteraction = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 760));
  late final AnimationController _earthInteraction = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 980));
  late final AnimationController _lovePaint = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 920));
  bool _isLoved = false;
  final Set<String> _savedPassages = <String>{'Psalm 23:1'};
  final List<String> _recentPassages = <String>['Genesis 1:1'];
  String _currentPassage = 'Genesis 1:1';
  String _selectedBook = 'Genesis';
  int _selectedChapter = 1;
  int _readingSeconds = 0;
  bool _readingActive = false;
  double _readingProgress = 0;
  Timer? _readingClock;
  BiblicalCharacter? get character =>
      _characters.isEmpty
          ? const BiblicalCharacter(
              name: 'Adam',
              role: 'Biblical character',
              path: 'old_testament/adam/adam.webp',
              age: '930 years',
              ageReference: 'Genesis 5:5',
              testament: 'Old Testament',
            )
          : _characters[_selectedCharacter];

  @override
  void initState() {
    super.initState();
    _loadCharacters();
    _readingClock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _readingActive) setState(() { _readingSeconds++; _readingProgress = (_readingSeconds / 1200).clamp(0, 1).toDouble(); });
    });
  }

  Future<void> _loadCharacters() async {
    try {
      final raw = await rootBundle.loadString(
        '${avatarRoot}character_catalog.json');
      final data = (jsonDecode(raw) as List).cast<Map<String,dynamic>>();
      final loaded = data.map(BiblicalCharacter.fromJson).toList();
      // The first character in the dashboard is Adam, matching the current study sequence.
      loaded.sort((a,b) {
        if (a.name == 'Adam' && b.name != 'Adam') return -1;
        if (b.name == 'Adam' && a.name != 'Adam') return 1;
        return a.name.compareTo(b.name);
      });
      if (mounted) setState(() => _characters = loaded);
      _portrait.forward();
    } catch (_) {
      // The layout remains usable if the catalogue is temporarily unavailable.
    }
  }

  @override
  void dispose() {
    _readingClock?.cancel();
    _roll.dispose(); _portrait.dispose(); _ambient.dispose();
    _portraitInteraction.dispose(); _earthInteraction.dispose(); _lovePaint.dispose();
    super.dispose();
  }

  void _animateNav() => _roll.forward(from: 0);

  void _paintLove() {
    setState(() => _isLoved = !_isLoved);
    _lovePaint.forward(from: 0);
  }

  void _openScriptureSearch() {
    final desktop = MediaQuery.sizeOf(context).width >= 850;
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    showGeneralDialog(
      context: context, barrierDismissible: true, barrierLabel: 'Close scripture search',
      barrierColor: ink.withOpacity(.38),
      transitionDuration: !desktop
          ? const Duration(milliseconds: 260)
          : (reduced ? const Duration(milliseconds: 1) : const Duration(milliseconds: 300)),
      pageBuilder: (context, animation, secondary) => _ScriptureSearchLayer(onOpenPassage: _openPassage),
      transitionBuilder: (context, animation, secondary, child) {
        final reducedHere = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        if (!desktop) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 13 * animation.value, sigmaY: 13 * animation.value),
              child: ScaleTransition(
                scale: Tween(begin: .96, end: 1.0).animate(curved),
                child: child,
              ),
            ),
          );
        }
        if (reducedHere) return FadeTransition(opacity: curved, child: child);
        return FadeTransition(
          opacity: curved,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 13 * animation.value, sigmaY: 13 * animation.value),
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .012), end: Offset.zero).animate(curved),
              child: ScaleTransition(scale: Tween(begin: .965, end: 1.0).animate(curved), child: child),
            ),
          ),
        );
      },
    );
  }

  void _openDailyScriptureStatus() {
    final desktop = MediaQuery.sizeOf(context).width >= 850;
    Navigator.of(context).push<void>(desktop
        ? WayNorthDesktopTransitions.page<void>(
            (_) => const DailyScriptureStatusScreen(),
            settingsName: '/daily-scripture',
            reducedMotion: MediaQuery.maybeOf(context)?.disableAnimations ?? false,
          )
        : MaterialPageRoute<void>(builder: (_) => const DailyScriptureStatusScreen()));
  }

  void _openHomeMenu() => WayNorthDesktopTransitions.showExperienceDialog<void>(
    context: context,
    barrierLabel: 'Close WAY/NORTH menu',
    barrierColor: ink.withOpacity(.30),
    builder: (dialogContext) => _WayNorthCommandMenu(onSelect: (label) {
      Navigator.pop(dialogContext);
      if (label == 'Choose your companion') _openCharacterPicker();
      else if (label == 'Search Scripture') _openScriptureSearch();
      else if (label == 'Daily Scripture') {
        _openDailyScriptureStatus();
      } else _openWorkspace(label);
    }),
  );

  void _openWorkspace(String destination) =>
      WayNorthDesktopTransitions.showExperienceDialog<void>(
    context: context,
    barrierLabel: 'Close $destination workspace',
    barrierColor: ink.withOpacity(.34),
    builder: (_) => _WayNorthWorkspacePage(
      title: destination,
      characters: _characters,
      savedPassages: _savedPassages.toList(),
      recentPassages: _recentPassages,
      currentPassage: _currentPassage,
      readingSeconds: _readingSeconds,
      readingProgress: _readingProgress,
      onOpenPassage: _openPassage,
      onToggleBookmark: (ref) => setState(() {
        if (!_savedPassages.add(ref)) _savedPassages.remove(ref);
      }),
      onChooseCharacter: () { Navigator.pop(context); _openCharacterPicker(); },
      onSelectCharacter: _selectCharacter,
      onSearch: () { Navigator.pop(context); _openScriptureSearch(); },
    ),
  );

  void _openPassage(String reference) {
    setState(() {
      _readingActive = true;
      _currentPassage = reference;
      _recentPassages.remove(reference);
      _recentPassages.insert(0, reference);
      if (_recentPassages.length > 8) _recentPassages.removeLast();
    });
    _openWorkspace('Reading · $reference');
  }

  void _openBibleLibrary() => _openWorkspace('Bible');

  void _selectCharacter(String name) {
    final index = _characters.indexWhere((person) => person.name == name);
    if (index >= 0) {
      setState(() => _selectedCharacter = index);
      _portrait.forward(from: 0);
      Navigator.pop(context);
    }
  }


  void _showHomeNotice(String title) =>
      WayNorthDesktopTransitions.showExperienceDialog<void>(
    context: context,
    barrierLabel: 'Close notification',
    builder: (ctx) {
      final desktop = MediaQuery.sizeOf(ctx).width >= 850;
      final dialog = AlertDialog(
        backgroundColor: desktop ? Colors.transparent : const Color(0xFFFAFAF8),
        elevation: desktop ? 0 : 6,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
        content: Text(_menuDescription(title), style: const TextStyle(color: grey, height: 1.5)),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it', style: TextStyle(color: champagneRoseGold)))],
      );
      if (!desktop) return dialog;
      return Dialog(backgroundColor: Colors.transparent, elevation: 0,
        child: _NorthGlass(radius: 26, padding: EdgeInsets.zero,
          child: ClipRRect(borderRadius: BorderRadius.circular(26), child: dialog)));
    });

  String _menuDescription(String title) => switch (title) {
    'Reading rhythm' => 'Your reading rhythm brings together daily progress, streaks and the next passage in your journey.',
    'Saved passages' => 'Keep meaningful verses close. Your saved Scripture collection will live here.',
    'Your companion' => 'Meet the people of Scripture and choose the character who accompanies your journey.',
    'Appearance & ambience' => 'A calm workspace for your study. Appearance controls will be available here.',
    'Help & guidance' => 'Find guidance for searching Scripture, exploring characters and navigating WAY/NORTH.',
    _ => 'WAY/NORTH — a quieter space to explore the Word.',
  };

  void _openCharacterPicker() {
    if (_characters.isEmpty) return;
    WayNorthDesktopTransitions.showExperienceDialog<void>(
      context: context,
      barrierLabel: 'Close companion picker',
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFFF8F8F6),
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: SizedBox(
          width: 680, height: 620,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22,20,16,14),
              child: Row(children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR CHARACTER', style: TextStyle(fontSize:10,
                      letterSpacing:2, fontWeight:FontWeight.w700, color:grey)),
                    SizedBox(height:5),
                    Text('Choose your companion', style: TextStyle(fontSize:22,
                      fontWeight:FontWeight.w700, color:ink)),
                  ])),
                IconButton(onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(WayNorthIcons.x)),
              ]),
            ),
            Expanded(child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(18,4,18,20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: .78),
              itemCount: _characters.length,
              itemBuilder: (context,index) {
                final c = _characters[index];
                final active = index == _selectedCharacter;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() => _selectedCharacter = index);
                    _portrait.forward(from: 0);
                    _animateNav();
                    Navigator.pop(dialogContext);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: active ? champagneRoseGoldTint : white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: active ? champagneRoseGold : const Color(0xFFECECEA))),
                    child: Column(children: [
                      Expanded(child: Image.asset('$avatarRoot${c.path}',
                        fit: BoxFit.contain, errorBuilder: (_,__,___) =>
                          const Icon(WayNorthIcons.user, size:54, color:grey))),
                      const SizedBox(height:5),
                      Text(c.name, maxLines:1, overflow:TextOverflow.ellipsis,
                        style: const TextStyle(fontSize:13, fontWeight:FontWeight.w700,color:ink)),
                      Text(c.role, maxLines:1, overflow:TextOverflow.ellipsis,
                        style: const TextStyle(fontSize:9,color:grey)),
                      if (active) const Icon(WayNorthIcons.checkCircle, color:champagneRoseGold,size:16),
                    ]),
                  ),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final desktop = constraints.maxWidth >= 850;
    final dashboardLayers = Stack(
      children: [
        Positioned.fill(
          child: desktop ? _desktopDashboard() : _mobileDashboard(),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: desktop ? 18 : 10),
            child: _NavigationDeck(
              desktop: desktop,
              selected: desktop ? _desktopNav : _mobileNav,
              roll: _roll,
              onTap: (index) {
                setState(() {
                  if (desktop) {
                    _desktopNav = index;
                  } else {
                    _mobileNav = index;
                  }
                });
                _animateNav();
                if (desktop) {
                  switch (index) {
                    case 0:
                      _openWorkspace('Journey');
                      break;
                    case 1:
                      _openBibleLibrary();
                      break;
                    case 2:
                      break;
                    case 3:
                      _openWorkspace('People');
                      break;
                    case 4:
                      _openWorkspace('Profile');
                      break;
                  }
                }
              },
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      // Mobile content is edge-to-edge: it paints beneath the transparent
      // status bar. Keep the bottom inset so navigation controls clear the
      // system gesture area. Desktop retains its conventional safe bounds.
      body: SafeArea(
        top: desktop,
        child: desktop
            ? BackdropGroup(child: dashboardLayers)
            : dashboardLayers,
      ),
    );
  });

  Widget _desktopDashboard() => LayoutBuilder(builder: (context, viewport) {
    final narrowDesktop = viewport.maxWidth < 1120;
    final horizontalInset = viewport.maxWidth < 1180 ? 22.0 : 30.0;
    Widget leftWorkspace() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('YOUR BIBLE JOURNEY', style: TextStyle(
          fontFamily: 'Oswald', fontSize: 10, letterSpacing: 2.1,
          fontWeight: FontWeight.w800, color: grey)),
        const SizedBox(height: 5),
        const Text('Stay close to the Word.', style: TextStyle(
          fontFamily: 'SpaceGrotesk', fontSize: 30, height: 1.03,
          fontWeight: FontWeight.w700, color: ink, letterSpacing: -.8)),
        const SizedBox(height: 13),
        Expanded(flex: 62, child: WayNorthDesktopReveal(
          delay: const Duration(milliseconds: 210),
          duration: WayNorthMotion.surface,
          child: WayNorthDesktopHover(
            child: WayNorthDesktopPressFeedback(
              child: _NorthStudySurface(
              animation: _ambient, progress: _readingProgress,
              seconds: _readingSeconds, currentPassage: _currentPassage,
              onContinue: () => _openPassage(_currentPassage),
              onBookmark: () => setState(() => _savedPassages.add(_currentPassage)),
              onExplore: _openScriptureSearch))))),
        const SizedBox(height: 11),
        Expanded(flex: 38, child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 25,
              child: WayNorthDesktopReveal(
                delay: const Duration(milliseconds: 285),
                child: WayNorthDesktopHover(
                  child: WayNorthDesktopPressFeedback(
                    child: _NorthDeviceSurface(onTap: _openBibleLibrary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 36,
              child: WayNorthDesktopReveal(
                delay: const Duration(milliseconds: 335),
                child: WayNorthDesktopHover(
                  child: WayNorthDesktopPressFeedback(
                    child: _NorthDarkSurface(
                    animation: _ambient,
                    passage: _currentPassage,
                    progress: _readingProgress,
                    onTap: () => _openPassage(_currentPassage),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 39,
              child: WayNorthDesktopReveal(
                delay: const Duration(milliseconds: 385),
                child: WayNorthDesktopHover(
                  child: WayNorthDesktopPressFeedback(
                    child: _LibraryCard(
                    animation: _ambient,
                    interaction: _earthInteraction,
                    onExplore: () => _openWorkspace('Scripture Explorer'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        )),
      ],
    );

    Widget companionWorkspace() => WayNorthDesktopReveal(
      delay: const Duration(milliseconds: 300),
      duration: WayNorthMotion.hero,
      offset: const Offset(.012, .008),
      child: _NorthCompanionComposition(
        character: character, portrait: _portrait, interaction: _portraitInteraction,
        waveformAnimation: _ambient,
        onChoose: _openCharacterPicker,
        onExplore: () => _openWorkspace('Character Connections'),
        characterCount: _characters.length, onLove: _paintLove,
        isLoved: _isLoved, loveAnimation: _lovePaint));

    return DecoratedBox(
      key: const ValueKey('desktop_canvas_atmosphere'),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8F7F5), Color(0xFFF3F2F0), Color(0xFFF5F3F1)],
          stops: [0, .58, 1],
        ),
      ),
      child: WayNorthDesktopAtmosphere(
        child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalInset, 18, horizontalInset, 12),
        child: Column(children: [
        KeyedSubtree(
          key: const ValueKey('desktop_fixed_application_header'),
          child: WayNorthDesktopReveal(
            delay: Duration.zero, duration: WayNorthMotion.surface,
            offset: const Offset(0, -.012),
            child: _TopBar(desktop: true, onProfile: _openCharacterPicker,
              onSearch: _openScriptureSearch, onMenu: _openHomeMenu,
              onNotifications: () => _showHomeNotice('Your notifications'))),
        ),
        const SizedBox(height: 10),
        Expanded(child: LayoutBuilder(builder: (context, contentViewport) {
          final workspaceHeight = narrowDesktop
              ? 1018.0
              : (contentViewport.maxHeight - 48).clamp(470.0, 610.0).toDouble();
          return SingleChildScrollView(
            key: const ValueKey('desktop_dashboard_scroll_content'),
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 146),
            child: Column(children: [
              const WayNorthDesktopReveal(
                delay: Duration(milliseconds: 70), duration: WayNorthMotion.surface,
                child: _DesktopWelcomeBar()),
              const SizedBox(height: 12),
              WayNorthDesktopReveal(
                delay: const Duration(milliseconds: 145),
                duration: WayNorthMotion.hero,
                offset: const Offset(0, .012),
                child: SizedBox(
                height: workspaceHeight,
                child: narrowDesktop
                    ? Column(children: [
                        SizedBox(height: 510, child: leftWorkspace()),
                        const SizedBox(height: 18),
                        SizedBox(height: 490, child: companionWorkspace()),
                      ])
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 56, child: leftWorkspace()),
                          const SizedBox(width: 18),
                          Expanded(flex: 44, child: companionWorkspace()),
                        ],
                      ),
                ),
              ),
              const SizedBox(height: 16),
              WayNorthDesktopReveal(
                delay: const Duration(milliseconds: 260),
                child: _LivingInsightsStrip(readingSeconds: _readingSeconds)),
              // Milestone 15: the Verse of the Day is intentionally the final
              // desktop home-screen element. Existing dashboard sections above
              // retain their established order and design.
              WayNorthDesktopReveal(
                delay: const Duration(milliseconds: 330),
                duration: WayNorthMotion.hero,
                child: WayNorthDesktopHover(
                  child: const DailyScriptureHero(),
                ),
              ),
            ]),
          );
        })),
      ]),
      ),
      ),
    );
  });


  Widget _mobileDashboard() => CustomScrollView(
    physics: const BouncingScrollPhysics(),
    slivers:[
      // The mobile reference begins directly with the weekday strip beneath
      // the system status area; unlike desktop, it has no branded top toolbar.
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,20,18,0),
        child:_WeekStrip())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,18,18,0),
        child:_ModeSelector())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,0,16,0),
        child: Column(children:[
          const SizedBox(height:10),
          Text('${_characters.map((c)=>c.name).toSet().length}', style:const TextStyle(fontSize:78,height:1.02,
            letterSpacing:-4,fontWeight:FontWeight.w500,color:ink)),
          const Text('Biblical people represented', style:TextStyle(
            fontSize:16,color:ink,fontWeight:FontWeight.w500)),
          const SizedBox(height:18),
          Row(children:[
            Expanded(child:_MobileMetricCard(icon:WayNorthIcons.bookOpen,
              title:'Books of the Bible',value:'66')),
            const SizedBox(width:10),
            Expanded(child:_MobileMetricCard(icon:WayNorthIcons.bookOpenText,
              title:'Avatar portraits',value:'${_characters.length}')),
          ]),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,24,18,10),
        child: const Text('Daily discoveries',style:TextStyle(
          fontSize:18,fontWeight:FontWeight.w700,color:ink)))),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,0,16,0),
        child: Row(children:[
          Expanded(child:SizedBox(height:194,child:_DailyReadingCard())),
          const SizedBox(width:10),
          Expanded(child:SizedBox(height:194,child:_DailyCharacterCard(
            character:character,onTap:_openCharacterPicker))),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,12,16,10),
        child:SizedBox(height:128,child:_MobileBottomCard(character:character,
          onTap:_openCharacterPicker)))),
      const SliverToBoxAdapter(child:Padding(
        padding:EdgeInsets.fromLTRB(16,12,16,108),
        child:SizedBox(height:220,child:_BibleVerseCarousel()))),
    ],
  );
}



// Desktop-only living dashboard widgets. All visual metrics are derived from app-session state;
// the heartbeat is explicitly an illustrative animation, never a physiological measurement.
class _DesktopWelcomeBar extends StatefulWidget {
  const _DesktopWelcomeBar({super.key});
  @override State<_DesktopWelcomeBar> createState()=>_DesktopWelcomeBarState();
}
class _DesktopWelcomeBarState extends State<_DesktopWelcomeBar> {
  late DateTime _now;
  Timer? _clock, _weatherRefresh;
  bool _loading=true;
  String _place='Finding your location…', _weatherLabel='Getting live weather';
  double? _temperature, _feelsLike;
  int? _humidity, _weatherCode;
  double? _wind;
  String? _weatherError;
  double? _geocodedLatitude, _geocodedLongitude;
  @override void initState(){super.initState();_now=DateTime.now();
    _clock=Timer.periodic(const Duration(seconds:30),(_){if(mounted)setState(()=>_now=DateTime.now());});
    _refreshWeather();
    _weatherRefresh=Timer.periodic(const Duration(minutes:30),(_)=>_refreshWeather());
  }
  @override void dispose(){_clock?.cancel();_weatherRefresh?.cancel();super.dispose();}
  Future<void> _refreshWeather({bool retryPlaceLookup=false}) async {
    if(!mounted)return; setState(()=>_loading=true);
    try {
      final enabled=await Geolocator.isLocationServiceEnabled();
      if(!enabled) throw Exception('Location services are turned off.');
      var permission=await Geolocator.checkPermission();
      if(permission==LocationPermission.denied) permission=await Geolocator.requestPermission();
      if(permission==LocationPermission.denied || permission==LocationPermission.deniedForever){
        throw Exception(permission==LocationPermission.deniedForever?'Location permission is blocked. Enable it in system or browser settings.':'Location permission was not granted.');
      }
      final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.medium,timeLimit:Duration(seconds:18)));
      final weatherUri=Uri.https('api.open-meteo.com','/v1/forecast',{
        'latitude':pos.latitude.toString(),'longitude':pos.longitude.toString(),
        'current':'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m',
        'timezone':'auto','forecast_days':'1'});
      final response=await http.get(weatherUri).timeout(const Duration(seconds:18));
      if(response.statusCode!=200) throw Exception('Weather service returned ${response.statusCode}.');
      final body=jsonDecode(response.body) as Map<String,dynamic>;
      final current=body['current'] as Map<String,dynamic>;
      String place = (_place != 'Finding your location…' && _place != 'Location unavailable' && _place.isNotEmpty) ? _place : '${pos.latitude.toStringAsFixed(2)}°, ${pos.longitude.toStringAsFixed(2)}°';
      final movedEnough = retryPlaceLookup || _geocodedLatitude == null || _geocodedLongitude == null ||
          (pos.latitude - _geocodedLatitude!).abs() > 0.01 ||
          (pos.longitude - _geocodedLongitude!).abs() > 0.01;
      if (movedEnough) try {
        final geo=await http.get(Uri.https('nominatim.openstreetmap.org','/reverse',{'format':'jsonv2','lat':pos.latitude.toString(),'lon':pos.longitude.toString(),'zoom':'10','addressdetails':'1'}),headers:{'Accept':'application/json','User-Agent':'WAYNORTH-Bible-Desktop/1.0'}).timeout(const Duration(seconds:10));
        if(geo.statusCode==200){final g=jsonDecode(geo.body) as Map<String,dynamic>; final a=(g['address']??{}) as Map<String,dynamic>; final city=a['city']??a['town']??a['village']??a['municipality']??a['county']; final state=a['state']; final country=a['country']; place=[city,state,country].where((x)=>x!=null && x.toString().isNotEmpty).join(', '); if(place.isEmpty) place=g['display_name']?.toString()??place; if(place.isNotEmpty){_geocodedLatitude=pos.latitude;_geocodedLongitude=pos.longitude;}}
      } catch (_) { /* Coordinates still identify the requested weather location. */ }
      finally { if(movedEnough){_geocodedLatitude=pos.latitude;_geocodedLongitude=pos.longitude;} }
      if(!mounted)return;
      setState((){_place=place;_temperature=(current['temperature_2m'] as num?)?.toDouble();_feelsLike=(current['apparent_temperature'] as num?)?.toDouble();_humidity=(current['relative_humidity_2m'] as num?)?.round();_wind=(current['wind_speed_10m'] as num?)?.toDouble();_weatherCode=(current['weather_code'] as num?)?.round();_weatherLabel=_weatherDescription(_weatherCode??0);_weatherError=null;_loading=false;});
    } catch(e){if(!mounted)return;setState(() {_loading=false;_weatherError=e.toString().replaceFirst('Exception: ','');if(_place=='Finding your location…')_place='Location unavailable';});}
  }
  String _weatherDescription(int c){if(c==0)return 'Clear sky';if([1,2].contains(c))return 'Partly cloudy';if(c==3)return 'Overcast';if([45,48].contains(c))return 'Foggy';if([51,53,55,56,57].contains(c))return 'Drizzle';if([61,63,65,66,67,80,81,82].contains(c))return 'Rain showers';if([71,73,75,77,85,86].contains(c))return 'Snow';if([95,96,99].contains(c))return 'Thunderstorm';return 'Current conditions';}
  IconData get _weatherIcon {final c=_weatherCode??0;if(c==0)return WayNorthIcons.sun;if([1,2,3,45,48].contains(c))return WayNorthIcons.cloud;if([95,96,99].contains(c))return WayNorthIcons.cloudLightning;if([51,53,55,56,57,61,63,65,66,67,80,81,82].contains(c))return WayNorthIcons.cloudRain;return WayNorthIcons.snowflake;}
  @override Widget build(BuildContext context) {
    final hour = _now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final date = MaterialLocalizations.of(context).formatFullDate(_now);
    final time = TimeOfDay.fromDateTime(_now).format(context);
    final timeZone = _now.timeZoneName.isEmpty
        ? 'LOCAL TIME'
        : '${_now.timeZoneName.toUpperCase()} · LOCAL TIME';

    Widget greetingBlock() => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(WayNorthIcons.sun, color: champagneRoseGold, size: 27),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$greeting, welcome back',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$date  ·  Your quiet space to explore the Word',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9, color: grey),
                  ),
                ],
              ),
            ),
          ],
        );

    Widget locationBlock() => ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(WayNorthIcons.mapPin, size: 15, color: champagneRoseGold),
              const SizedBox(width: 5),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    Text(
                      _weatherError ?? 'AUTOMATIC LOCATION',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 7,
                        letterSpacing: .65,
                        color: grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    Widget weatherBlock() => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_weatherIcon, color: champagneRoseGold, size: 24),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _loading
                      ? '—'
                      : _temperature == null
                          ? '—'
                          : '${_temperature!.round()}°',
                  style: const TextStyle(
                    fontFamily: 'SmoochSans',
                    fontSize: 27,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                Text(
                  _loading ? 'WEATHER' : _weatherLabel.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 7,
                    letterSpacing: .65,
                    fontWeight: FontWeight.w800,
                    color: grey,
                  ),
                ),
              ],
            ),
          ],
        );

    Widget humidityBlock() => _humidity == null
        ? const SizedBox.shrink()
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_humidity%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const Text(
                'HUMIDITY',
                style: TextStyle(fontSize: 6, letterSpacing: .6, color: grey),
              ),
            ],
          );

    Widget refreshControl() => IconButton(
          tooltip: _weatherError ?? 'Refresh location and weather',
          onPressed: _loading
              ? null
              : () => _refreshWeather(retryPlaceLookup: true),
          icon: Icon(
            _loading ? WayNorthIcons.hourglassHigh : WayNorthIcons.arrowsClockwise,
            size: 17,
            color: _loading ? grey.withOpacity(.55) : grey,
          ),
          visualDensity: VisualDensity.compact,
          splashRadius: 18,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 30, height: 34),
        );

    Widget clockBlock() => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: const TextStyle(
                fontFamily: 'SmoochSans',
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              timeZone,
              style: const TextStyle(
                fontSize: 6.5,
                letterSpacing: .75,
                fontWeight: FontWeight.w800,
                color: grey,
              ),
            ),
          ],
        );

    Widget attribution() => Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 9,
          children: [
            InkWell(
              onTap: () => launchUrl(Uri.parse('https://open-meteo.com/')),
              child: const Text(
                'Weather data: Open-Meteo',
                style: TextStyle(
                  fontSize: 7,
                  color: grey,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            InkWell(
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(
                  fontSize: 7,
                  color: grey,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1050;
        final details = Wrap(
          alignment: compact ? WrapAlignment.start : WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: compact ? 18 : 20,
          runSpacing: 10,
          children: [
            locationBlock(),
            weatherBlock(),
            humidityBlock(),
            refreshControl(),
            clockBlock(),
          ],
        );

        return Container(
          key: const ValueKey('desktop_welcome_background_strip'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!compact)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: greetingBlock()),
                    const SizedBox(width: 22),
                    Expanded(flex: 7, child: details),
                  ],
                )
              else ...[
                greetingBlock(),
                const SizedBox(height: 12),
                details,
              ],
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: attribution(),
              ),
            ],
          ),
        );
      },
    );
  }
}


/// Christian Discovery dashboard feature backed by the frozen WN-0001..WN-0808
/// offline collection. Recent IDs are persisted so rotations avoid repetition.
class _ChristianDiscoveryEntry {
  final String id, category, title, question, fact;
  final String fullDiscovery, understanding, biblicalConnection, references,
      additionalScripture, historicalContext, importantNote, researchSources;

  const _ChristianDiscoveryEntry({
    required this.id, required this.category, required this.title,
    required this.question, required this.fact, required this.fullDiscovery,
    required this.understanding, required this.biblicalConnection,
    required this.references, required this.additionalScripture,
    required this.historicalContext, required this.importantNote,
    required this.researchSources,
  });

  factory _ChristianDiscoveryEntry.fromJson(Map<String, dynamic> json) =>
      _ChristianDiscoveryEntry(
        id: json['id'] as String? ?? '',
        category: json['category'] as String? ?? 'Christian Discovery',
        title: json['short_title'] as String? ?? '',
        question: json['dashboard_question'] as String? ?? 'Did you know?',
        fact: json['dashboard_fact'] as String? ?? '',
        fullDiscovery: json['full_discovery'] as String? ?? '',
        understanding: json['understanding_the_discovery'] as String? ?? '',
        biblicalConnection: json['biblical_connection'] as String? ?? '',
        references: json['supporting_bible_references'] as String? ?? '',
        additionalScripture: json['additional_scripture'] as String? ?? '',
        historicalContext: json['historical_context'] as String? ?? '',
        importantNote: json['important_note'] as String? ?? '',
        researchSources: json['research_sources'] as String? ?? '',
      );
}

class _ChristianDiscoveryCard extends StatefulWidget {
  const _ChristianDiscoveryCard();

  @override
  State<_ChristianDiscoveryCard> createState() => _ChristianDiscoveryCardState();
}

class _ChristianDiscoveryCardState extends State<_ChristianDiscoveryCard> {
  static const _assetPath = 'assets/data/christian_discoveries_808.json';
  static const _historyKey = 'waynorth.discovery.recent.ids';
  static const _historyLimit = 24;
  static const _bookmarkKey = 'waynorth.discovery.bookmarked.ids';

  List<_ChristianDiscoveryEntry> _entries = const [];
  _ChristianDiscoveryEntry? _current;
  List<String> _recentIds = [];
  Set<String> _bookmarkedIds = <String>{};
  bool _loading = true;
  bool _rotating = false;
  String? _loadError;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _loadDiscoveries();
  }

  Future<void> _loadDiscoveries() async {
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = decoded
          .map((item) => _ChristianDiscoveryEntry.fromJson(
              item as Map<String, dynamic>))
          .where((entry) =>
              entry.id.isNotEmpty && entry.title.isNotEmpty && entry.fact.isNotEmpty)
          .toList(growable: false);

      // Validate the frozen sequence before exposing it to the dashboard.
      final expectedIds = List<String>.generate(
          808, (index) => 'WN-${(index + 1).toString().padLeft(4, '0')}');
      if (entries.length != 808 ||
          !entries.asMap().entries.every(
              (item) => item.value.id == expectedIds[item.key]) ||
          entries.any((entry) => entry.category.trim().isEmpty)) {
        throw const FormatException(
            'The Christian Discovery collection is incomplete or out of sequence.');
      }

      final prefs = await SharedPreferences.getInstance();
      final history = prefs.getStringList(_historyKey) ?? <String>[];
      final bookmarks = prefs.getStringList(_bookmarkKey) ?? <String>[];
      final recent = history.where((id) => entries.any((entry) => entry.id == id))
          .toList(growable: true);
      final candidates = entries.where((entry) => !recent.contains(entry.id)).toList();
      final selected = candidates.isNotEmpty
          ? candidates[_random.nextInt(candidates.length)]
          : entries[_random.nextInt(entries.length)];

      if (!mounted) return;
      setState(() {
        _entries = entries;
        _recentIds = recent;
        _bookmarkedIds = bookmarks.where(
            (id) => entries.any((entry) => entry.id == id)).toSet();
        _current = selected;
        _loading = false;
      });
      await _remember(selected.id);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Discoveries are temporarily unavailable.';
        _loading = false;
      });
    }
  }

  Future<void> _remember(String id) async {
    final updated = <String>[
      ..._recentIds.where((recentId) => recentId != id),
      id,
    ];
    if (updated.length > _historyLimit) {
      updated.removeRange(0, updated.length - _historyLimit);
    }
    _recentIds = updated;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_historyKey, updated);
    } catch (_) {
      // The discovery still works if device storage is unavailable.
    }
  }

  Future<void> _rotate() async {
    if (_rotating || _entries.length < 2) return;
    setState(() => _rotating = true);
    final currentId = _current?.id;
    final candidates = _entries.where((entry) =>
        entry.id != currentId && !_recentIds.contains(entry.id)).toList();
    final fallback = _entries.where((entry) => entry.id != currentId).toList();
    final pool = candidates.isNotEmpty ? candidates : fallback;
    if (pool.isEmpty) {
      if (mounted) setState(() => _rotating = false);
      return;
    }
    final next = pool[_random.nextInt(pool.length)];
    if (!mounted) return;
    setState(() {
      _current = next;
      _rotating = false;
    });
    await _remember(next.id);
  }

  Future<void> _toggleBookmark(_ChristianDiscoveryEntry entry) async {
    final next = Set<String>.from(_bookmarkedIds);
    final wasSaved = next.contains(entry.id);
    if (wasSaved) {
      next.remove(entry.id);
    } else {
      next.add(entry.id);
    }
    setState(() => _bookmarkedIds = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_bookmarkKey, next.toList()..sort());
    } catch (_) {
      // Keep the in-session action functional if persistence is unavailable.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(wasSaved ? 'Discovery removed from saved items.' : 'Discovery saved for later.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
    }
  }

  Future<void> _openLibrary() async {
    if (_entries.isEmpty) return;

    await showDialog<void>(
      context: context,
      barrierColor: ink.withOpacity(.26),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 20,
        ),
        child: _NorthGlass(
          radius: 26,
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 620,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * .82,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CHRISTIAN DISCOVERIES',
                              style: TextStyle(
                                fontSize: 9,
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w800,
                                color: warmBronze,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Discovery Library',
                              style: TextStyle(
                                fontFamily: 'PlayfairDisplay',
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close library',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close_rounded, color: ink),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: champagneRoseGold.withOpacity(.22),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _entries.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: champagneRoseGold.withOpacity(.12),
                    ),
                    itemBuilder: (context, index) {
                      final item = _entries[index];
                      final isCurrent = item.id == _current?.id;

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 3,
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        subtitle: Text(
                          '${item.category} · ${item.id}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: grey,
                          ),
                        ),
                        trailing: Icon(
                          isCurrent
                              ? Icons.check_circle_rounded
                              : Icons.arrow_forward_ios_rounded,
                          size: isCurrent ? 17 : 13,
                          color: warmBronze,
                        ),
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          if (!mounted) return;
                          setState(() => _current = item);
                          _openDiscovery();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDiscovery() async {
    final entry = _current;
    if (entry == null) return;
    await showDialog<void>(
      context: context,
      barrierColor: ink.withOpacity(.26),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(dialogContext).width < 600 ? 12 : 22,
          vertical: MediaQuery.sizeOf(dialogContext).height < 800 ? 12 : 24,
        ),
        child: _NorthGlass(
          radius: 28,
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 680,
              maxHeight: (MediaQuery.sizeOf(dialogContext).height -
                  (MediaQuery.sizeOf(dialogContext).height < 800 ? 24 : 48))
                  .clamp(320.0, 700.0),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 20, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 6),
                                decoration: BoxDecoration(
                                  color: champagneRoseGoldTint,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                      color: champagneRoseGold.withOpacity(.30)),
                                ),
                                child: Text(entry.category.toUpperCase(),
                                  style: const TextStyle(fontSize: 9,
                                    letterSpacing: 1.1, fontWeight: FontWeight.w800,
                                    color: warmBronze)),
                              ),
                              const SizedBox(height: 10),
                              Text(entry.title,
                                style: const TextStyle(fontFamily: 'PlayfairDisplay',
                                  fontSize: 24, height: 1.16,
                                  fontWeight: FontWeight.w700, color: ink)),
                              const SizedBox(height: 6),
                              Text(entry.id,
                                style: const TextStyle(fontSize: 10,
                                  letterSpacing: 1.3, fontWeight: FontWeight.w800,
                                  color: champagneRoseGold)),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 2,
                          children: [
                            IconButton(
                              tooltip: _bookmarkedIds.contains(entry.id) ? 'Remove bookmark' : 'Save discovery',
                              onPressed: () => _toggleBookmark(entry),
                              icon: Icon(
                                _bookmarkedIds.contains(entry.id)
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: warmBronze,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Close discovery',
                              onPressed: () => Navigator.of(dialogContext).pop(),
                              icon: const Icon(Icons.close_rounded, color: ink),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: champagneRoseGold.withOpacity(.22)),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DiscoveryDetailSection(
                            title: 'THE DISCOVERY',
                            body: entry.fullDiscovery,
                            emphasized: true),
                          _DiscoveryDetailSection(
                            title: 'UNDERSTANDING THE DISCOVERY',
                            body: entry.understanding),
                          _DiscoveryDetailSection(
                            title: 'BIBLICAL CONNECTION',
                            body: entry.biblicalConnection),
                          _DiscoveryDetailSection(
                            title: 'SUPPORTING BIBLE REFERENCES',
                            body: entry.references),
                          _DiscoveryDetailSection(
                            title: 'ADDITIONAL SCRIPTURE',
                            body: entry.additionalScripture),
                          _DiscoveryDetailSection(
                            title: 'HISTORICAL CONTEXT',
                            body: entry.historicalContext),
                          _DiscoveryDetailSection(
                            title: 'IMPORTANT NOTE',
                            body: entry.importantNote),
                          _DiscoveryDetailSection(
                            title: 'RESEARCH SOURCES',
                            body: entry.researchSources),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: champagneRoseGold.withOpacity(.22)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                    child: Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => _toggleBookmark(entry),
                          icon: Icon(_bookmarkedIds.contains(entry.id)
                              ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                              size: 17),
                          label: Text(_bookmarkedIds.contains(entry.id) ? 'SAVED' : 'SAVE'),
                          style: TextButton.styleFrom(foregroundColor: warmBronze),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            _rotate();
                          },
                          icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                          label: const Text('ANOTHER DISCOVERY'),
                          style: TextButton.styleFrom(foregroundColor: warmBronze),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = _current;
    if (_loading) {
      return const Center(
        child: SizedBox(width: 20, height: 20,
          child: CircularProgressIndicator(strokeWidth: 2,
            color: champagneRoseGold)));
    }
    if (entry == null) {
      return Center(
        child: Text(_loadError ?? 'Discovery unavailable',
          style: const TextStyle(fontSize: 11, color: grey)));
    }

    return Semantics(
      button: true,
      label: 'Open Christian Discovery ${entry.id}: ${entry.title}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _openDiscovery,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF8F0E9), Color(0xFFF0E2D7), Color(0xFFF9F5F0)],
              ),
              border: Border.all(color: Colors.white.withOpacity(.95), width: 1),
              boxShadow: [
                BoxShadow(color: warmBronze.withOpacity(.07),
                  blurRadius: 14, offset: const Offset(0, 4)),
              ],
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -18,
                  child: IgnorePointer(
                    child: Icon(WayNorthIcons.sparkle, size: 84,
                      color: champagneRoseGold.withOpacity(.10)))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(13, 10, 11, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(width: 5, height: 5,
                          decoration: const BoxDecoration(
                            color: warmBronze, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Expanded(child: Text(entry.category.toUpperCase(),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 7.5, letterSpacing: .85,
                            fontWeight: FontWeight.w800, color: warmBronze))),
                        Text(entry.id,
                          style: TextStyle(fontSize: 7.5, letterSpacing: .7,
                            fontWeight: FontWeight.w800,
                            color: ink.withOpacity(.48))),
                        const SizedBox(width: 2),
                        SizedBox(width: 23, height: 23,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: 'Browse discovery library',
                            onPressed: _openLibrary,
                            icon: const Icon(Icons.library_books_rounded,
                                size: 13, color: warmBronze),
                          )),
                        SizedBox(width: 23, height: 23,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: 'Show another discovery',
                            onPressed: _rotating ? null : _rotate,
                            icon: _rotating
                                ? const SizedBox(width: 11, height: 11,
                                    child: CircularProgressIndicator(strokeWidth: 1.5,
                                      color: warmBronze))
                                : const Icon(Icons.refresh_rounded,
                                    size: 14, color: warmBronze),
                          )),
                      ]),
                      const SizedBox(height: 6),
                      Text(entry.title,
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'PlayfairDisplay',
                          fontSize: 13.2, height: 1.13, fontWeight: FontWeight.w700,
                          color: ink)),
                      const SizedBox(height: 4),
                      Expanded(child: Text(entry.fact,
                        maxLines: 3, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 9.2, height: 1.28,
                          fontWeight: FontWeight.w500, color: ink.withOpacity(.82)))),
                      Row(children: [
                        const Text('EXPLORE DISCOVERY',
                          style: TextStyle(fontSize: 7.5, letterSpacing: .8,
                            fontWeight: FontWeight.w800, color: warmBronze)),
                        const Spacer(),
                        Icon(Icons.arrow_forward_rounded, size: 12,
                          color: warmBronze.withOpacity(.85)),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiscoveryDetailSection extends StatelessWidget {
  final String title;
  final String body;
  final bool emphasized;
  const _DiscoveryDetailSection({
    required this.title, required this.body, this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    if (body.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 10, letterSpacing: 1.25,
          fontWeight: FontWeight.w800, color: warmBronze)),
        const SizedBox(height: 8),
        if (title == 'RESEARCH SOURCES')
          _DiscoverySourcesText(body: body.trim())
        else
          Text(body.trim(), style: TextStyle(
            fontFamily: emphasized ? 'DMSans' : null,
            fontSize: emphasized ? 14 : 12.5, height: 1.62,
            fontWeight: emphasized ? FontWeight.w500 : FontWeight.w400,
            color: ink.withOpacity(.92))),
      ]),
    );
  }
}


class _DiscoverySourcesText extends StatelessWidget {
  final String body;
  const _DiscoverySourcesText({required this.body});

  @override
  Widget build(BuildContext context) {
    final urlPattern = RegExp(r'https?://[^\s,;<>]+', caseSensitive: false);
    final matches = urlPattern.allMatches(body).toList();
    if (matches.isEmpty) {
      return Text(body, style: TextStyle(fontSize: 12.5, height: 1.62, color: ink.withOpacity(.92)));
    }
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in matches) {
      if (match.start > cursor) spans.add(TextSpan(text: body.substring(cursor, match.start)));
      var urlText = match.group(0)!;
      final trailing = RegExp(r'[.)\]]+$').firstMatch(urlText)?.group(0) ?? '';
      if (trailing.isNotEmpty) urlText = urlText.substring(0, urlText.length - trailing.length);
      spans.add(TextSpan(text: urlText, style: const TextStyle(color: warmBronze, decoration: TextDecoration.underline),
        recognizer: TapGestureRecognizer()..onTap = () async {
          final uri = Uri.tryParse(urlText);
          if (uri != null && await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
        }));
      if (trailing.isNotEmpty) spans.add(TextSpan(text: trailing));
      cursor = match.end;
    }
    if (cursor < body.length) spans.add(TextSpan(text: body.substring(cursor)));
    return RichText(text: TextSpan(style: TextStyle(fontSize: 12.5, height: 1.62, color: ink.withOpacity(.92)), children: spans));
  }
}

class _LivingInsightsStrip extends StatelessWidget {
  final int readingSeconds;
  const _LivingInsightsStrip({required this.readingSeconds});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 178,
    child: Row(children: [
      Expanded(child: WayNorthDesktopHover(
        cursor: SystemMouseCursors.basic,
        child: _InsightPanel(title: 'ACTIVITY OBSERVATORY',
          subtitle: 'Live reading-session progress', icon: WayNorthIcons.chartLine,
          child: _SessionChart(readingSeconds: readingSeconds)))),
      const SizedBox(width: 12),
      Expanded(child: WayNorthDesktopHover(
        cursor: SystemMouseCursors.basic,
        child: _InsightPanel(title: 'HEARTBEAT FLOW',
          subtitle: 'Illustrative ambient pulse · not a health reading',
          icon: WayNorthIcons.heart, child: const _HeartbeatFlow()))),
      const SizedBox(width: 12),
      Expanded(child: WayNorthDesktopHover(
        cursor: SystemMouseCursors.click,
        child: _InsightPanel(title: 'DID YOU KNOW?',
          subtitle: 'Christian Discovery · 808 curated entries',
          icon: WayNorthIcons.sparkle,
          child: const _ChristianDiscoveryCard()))),
    ]),
  );
}
class _InsightPanel extends StatelessWidget {
  final String title,subtitle; final IconData icon; final Widget child;
  const _InsightPanel({required this.title,required this.subtitle,required this.icon,required this.child});
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:white.withOpacity(.82),borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white),boxShadow:[BoxShadow(color:ink.withOpacity(.035),blurRadius:18,offset:const Offset(0,5))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,size:14,color:champagneRoseGold),const SizedBox(width:7),Expanded(child:Text(title,style:const TextStyle(fontSize:8,letterSpacing:1.05,fontWeight:FontWeight.w800,color:ink))),]),
      const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:8,color:grey)),const SizedBox(height:7),Expanded(child:child),
    ]));
}
class _SessionChart extends StatefulWidget {
  final int readingSeconds;
  const _SessionChart({required this.readingSeconds});
  @override State<_SessionChart> createState() => _SessionChartState();
}

class _SessionChartState extends State<_SessionChart> {
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 760),
      curve: Curves.easeOutCubic,
      builder: (context, reveal, _) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0,
          end: (widget.readingSeconds / 1200).clamp(0.0, 1.0)),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: reveal,
            child: CustomPaint(
              painter: _SessionChartPainter(progress),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionChartPainter extends CustomPainter {
  final double progress;
  _SessionChartPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final chartRect = Offset.zero & size;
    final gridPaint = Paint()
      ..color = ink.withOpacity(.075)
      ..strokeWidth = .65;
    // Airy, understated grid; the chart remains a live-session visualization.
    for (int i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Keep the original progression and live reading-session progress data.
    // Curves soften the same values; no historical points or metrics are added.
    final values = <double>[.82, .80, .78, .76, .74,
      .70 - (progress * .12), .69 - (progress * .22),
      .68 - (progress * .32), .67 - (progress * .42),
      .66 - (progress * .52)];
    final points = List<Offset>.generate(values.length, (i) => Offset(
      size.width * i / (values.length - 1), size.height * values[i]));
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final dx = (b.dx - a.dx) * .42;
      linePath.cubicTo(a.dx + dx, a.dy, b.dx - dx, b.dy, b.dx, b.dy);
    }
    final areaPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [champagneRoseGold.withOpacity(.20), champagneRoseGold.withOpacity(.015)],
      ).createShader(chartRect);
    canvas.drawPath(areaPath, areaPaint);

    // A subtle ambient halo beneath the clean primary stroke.
    canvas.drawPath(linePath, Paint()
      ..color = champagneRoseGold.withOpacity(.17)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    final linePaint = Paint()
      ..shader = const LinearGradient(colors: [warmBronze, champagneRoseGold, softMetallicGold])
          .createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 2.35
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    final last = points.last;
    canvas.drawCircle(last, 5.2, Paint()..color = champagneRoseGold.withOpacity(.13));
    canvas.drawCircle(last, 3.0, Paint()..color = champagneRoseGold);
    canvas.drawCircle(last, 1.15, Paint()..color = Colors.white.withOpacity(.92));
  }

  @override
  bool shouldRepaint(covariant _SessionChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _HeartbeatFlow extends StatefulWidget {
  const _HeartbeatFlow();
  @override State<_HeartbeatFlow> createState() => _HeartbeatFlowState();
}

class _HeartbeatFlowState extends State<_HeartbeatFlow> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 4200));
  bool _reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduced == _reducedMotion && (_pulse.isAnimating || reduced)) return;
    _reducedMotion = reduced;
    if (reduced) {
      _pulse.stop();
      _pulse.value = .18;
    } else {
      _pulse.repeat();
    }
  }

  @override void dispose() { _pulse.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, _) => CustomPaint(
      painter: _HeartbeatPainter(_pulse.value), child: const SizedBox.expand()));
}

/// Ambient, illustrative pulse line. It is intentionally not a clinical signal.
class _HeartbeatPainter extends CustomPainter {
  final double t;
  _HeartbeatPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final mid = size.height * .54;
    final amplitude = math.max(10.0, size.height * .27);
    final path = Path();
    const samples = 240;
    for (int i = 0; i <= samples; i++) {
      final xNorm = i / samples;
      // Several gently shaped pulse motifs create a balanced, flowing rhythm
      // instead of one disproportionate, needle-like spike in the card center.
      final phase = (xNorm * 2.35 - t) % 1.0;
      double gaussian(double center, double width) =>
          math.exp(-math.pow((phase - center) / width, 2));
      final softRise = gaussian(.34, .075) * .20;
      final mainPeak = gaussian(.47, .047) * .78;
      final trailingPeak = gaussian(.57, .065) * .30;
      final gentleDip = gaussian(.405, .055) * .16;
      final ambient = math.sin(xNorm * math.pi * 9 - t * math.pi * 2) * .035;
      final signal = softRise + mainPeak + trailingPeak - gentleDip + ambient;
      final y = mid - signal * amplitude;
      final point = Offset(size.width * xNorm, y);
      if (i == 0) { path.moveTo(point.dx, point.dy); }
      else { path.lineTo(point.dx, point.dy); }
    }

    final bounds = Offset.zero & size;
    final glow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [champagneRoseGold.withOpacity(.04), champagneRoseGold.withOpacity(.22), softMetallicGold.withOpacity(.10)],
      ).createShader(bounds)
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path, glow);

    final stroke = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [warmBronze, champagneRoseGold, lightChampagne, champagneRoseGold, softMetallicGold],
        stops: [0, .24, .52, .78, 1],
      ).createShader(bounds)
      ..strokeWidth = 2.15
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke);
  }

  @override bool shouldRepaint(covariant _HeartbeatPainter old) => old.t != t;
}

// Desktop reference rebuild: layered, airy surfaces and independently positioned portrait.
class _NorthGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color tint;

  const _NorthGlass({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = _NorthGlassTokens.defaultRadius,
    this.tint = const Color(0xBFFFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.maybeOf(context)?.highContrast ?? false;
    final materialTint = tint.withOpacity(
      math.min(tint.opacity, _NorthGlassTokens.maxSurfaceTintOpacity),
    );
    final fillTop = highContrast ? .92 : _NorthGlassTokens.surfaceFillTop;
    final fillBottom = highContrast ? .88 : _NorthGlassTokens.surfaceFillBottom;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: ink.withOpacity(_NorthGlassTokens.surfaceShadowOpacity),
            blurRadius: 24,
            spreadRadius: -5,
            offset: const Offset(0, 9),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(.34),
            blurRadius: 1,
            spreadRadius: 0,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter.grouped(
          enabled: !highContrast,
          filter: ui.ImageFilter.blur(
            sigmaX: _NorthGlassTokens.surfaceBlur,
            sigmaY: _NorthGlassTokens.surfaceBlur,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(highContrast ? .94 : fillTop),
                        materialTint.withOpacity(highContrast ? .94 : materialTint.opacity * .82),
                        materialTint.withOpacity(highContrast ? .92 : materialTint.opacity * .70),
                        _NorthGlassTokens.warmRefraction.withOpacity(
                          highContrast ? .88 : fillBottom,
                        ),
                      ],
                      stops: const [0, .24, .72, 1],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(
                        highContrast ? .98 : _NorthGlassTokens.edgeOpacity,
                      ),
                      width: 1,
                    ),
                  ),
                ),
              ),
              Padding(padding: padding, child: child),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _NorthGlassHighlightPainter(radius: radius),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NorthGlassHighlightPainter extends CustomPainter {
  final double radius;

  const _NorthGlassHighlightPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(.7),
      Radius.circular(radius),
    );

    // A restrained specular sweep defines the upper edge without drawing a
    // second opaque surface over the blurred content.
    final lowerShade = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          ink.withOpacity(.035),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, lowerShade);

    final topGlow = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.topRight,
        colors: [
          Color(0x00FFFFFF),
          Color(0xDFFFFFFF),
          Color(0x70FFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: [0, .28, .68, 1],
      ).createShader(Rect.fromLTWH(0, 0, size.width, math.max(2, size.height * .28)))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;
    canvas.drawRRect(rrect, topGlow);

    final innerEdge = Paint()
      ..color = _NorthGlassTokens.coolHighlight.withOpacity(_NorthGlassTokens.innerEdgeOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(2.2), Radius.circular(math.max(1, radius - 2))),
      innerEdge,
    );
  }

  @override
  bool shouldRepaint(covariant _NorthGlassHighlightPainter oldDelegate) =>
      oldDelegate.radius != radius;
}

class _NorthStudySurface extends StatelessWidget {
  final Animation<double> animation;
  final double progress;
  final int seconds;
  final String currentPassage;
  final VoidCallback onContinue, onBookmark, onExplore;

  const _NorthStudySurface({
    required this.animation,
    required this.progress,
    required this.seconds,
    required this.currentPassage,
    required this.onContinue,
    required this.onBookmark,
    required this.onExplore,
  });

  String get _duration =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final objective = progress.clamp(0.0, 1.0).toDouble();
    final percentage = (objective * 100).round();

    return Container(
      key: const ValueKey('desktop_scripture_study_surface'),
      child: _NorthGlass(
        radius: 25,
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 13),
        tint: const Color(0xF7FFFFFF),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact editorial heading and actions, following the reference's
            // ECG title row and small circular action controls.
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'TODAY’S STUDY',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.45,
                          fontWeight: FontWeight.w800,
                          color: grey,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'A little time in the Word goes a long way.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _StudyAction(
                  icon: WayNorthIcons.bookmarkSimple,
                  tooltip: 'Save current passage',
                  onTap: onBookmark,
                ),
                const SizedBox(width: 6),
                _StudyAction(
                  icon: WayNorthIcons.magnifyingGlass,
                  tooltip: 'Explore Scripture',
                  onTap: onExplore,
                ),
              ],
            ),
            const SizedBox(height: 13),

            // Three concise reading facts on the left; the daily objective is
            // the dominant numerical element on the right, like the reference.
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _NorthMetric(
                    label: 'CURRENT PASSAGE',
                    value: currentPassage,
                  ),
                ),
                _studyMetricDivider(),
                Expanded(
                  child: _NorthMetric(
                    label: 'READING TIME',
                    value: _duration,
                  ),
                ),
                _studyMetricDivider(),
                Expanded(
                  child: _NorthMetric(
                    label: 'READING STATUS',
                    value: progress >= 1
                        ? 'Goal met'
                        : (seconds > 0 ? 'In progress' : 'Not started'),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 1,
                  height: 42,
                  color: const Color(0xFFECE9E5),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: reducedMotion
                          ? Duration.zero : const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .18), end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        '$percentage%',
                        key: ValueKey('daily_objective_percentage_$percentage'),
                        style: const TextStyle(
                          fontFamily: 'SmoochSans', fontSize: 43, height: .82,
                          letterSpacing: -1.2, fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'daily objective',
                      style: TextStyle(fontSize: 8, color: grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Progress remains visible, but is deliberately quieter than the
            // percentage and the waveform.
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: objective),
                      duration: reducedMotion
                          ? Duration.zero : const Duration(milliseconds: 680),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 4,
                        backgroundColor: const Color(0xFFEAE7E2),
                        valueColor: const AlwaysStoppedAnimation(champagneRoseGold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(objective * 20).round()} of 20 min',
                  style: const TextStyle(
                    fontSize: 8,
                    color: grey,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(WayNorthIcons.circle, size: 6, color: champagneRoseGold),
                const SizedBox(width: 6),
                const Text(
                  'YOUR READING RHYTHM',
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                    color: grey,
                  ),
                ),
                const Spacer(),
                Text(
                  'TODAY · $_duration',
                  style: const TextStyle(fontSize: 8, color: grey),
                ),
              ],
            ),
            const SizedBox(height: 3),

            // The waveform receives the flexible visual area. Its painter is
            // intentionally unchanged here; waveform redesign is Milestone 4.
            Expanded(
              child: CustomPaint(
                key: const ValueKey('scripture_study_waveform'),
                painter: NorthDotWavePainter(animation: animation),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                _StudyAction(
                  icon: WayNorthIcons.play,
                  tooltip: 'Continue reading',
                  onTap: onContinue,
                  label: 'Continue reading',
                ),
                const Spacer(),
                const Text(
                  'DAILY GOAL · 20 MINUTES',
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: .7,
                    fontWeight: FontWeight.w800,
                    color: grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _studyMetricDivider() => Container(
        width: 1,
        height: 30,
        margin: const EdgeInsets.symmetric(horizontal: 9),
        color: const Color(0xFFF0EEEB),
      );
}

class _StudyAction extends StatelessWidget {
  final IconData icon; final String tooltip; final VoidCallback onTap; final String? label;
  const _StudyAction({required this.icon,required this.tooltip,required this.onTap,this.label});
  @override Widget build(BuildContext context)=>Tooltip(message:tooltip,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(padding:EdgeInsets.symmetric(horizontal:label==null?8:10,vertical:7),decoration:BoxDecoration(color:label==null?const Color(0xFFF4F2EF):champagneRoseGoldTint,borderRadius:BorderRadius.circular(18)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:13,color:label==null?ink:champagneRoseGold),if(label!=null)...[const SizedBox(width:5),Text(label!,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w800,color:ink))]]))));
}

class _NorthMetric extends StatelessWidget {
  final String label,value; const _NorthMetric({required this.label,required this.value});
  @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(label,style:const TextStyle(fontSize:8,letterSpacing:1,fontWeight:FontWeight.w800,color:grey)),
    const SizedBox(height:5),Text(value,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:ink)),
  ]);
}

class _NorthDeviceSurface extends StatelessWidget {
  final VoidCallback onTap; const _NorthDeviceSurface({required this.onTap});
  @override Widget build(BuildContext context)=>_NorthGlass(radius:22,padding:const EdgeInsets.all(12),child:Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
      const Text('YOUR LIBRARY',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:8,letterSpacing:1.1,fontWeight:FontWeight.w800,color:grey)),
      const SizedBox(height:7),
      const Icon(WayNorthIcons.bookOpen,size:21,color:champagneRoseGold),
      const SizedBox(height:4),
      const Text('Books of the Bible',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:2),
      const Text('66 books · Old & New Testament',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:7,color:grey)),
      const SizedBox(height:6),
      const Row(children:[Icon(WayNorthIcons.checkCircle,size:10,color:green),SizedBox(width:4),Flexible(child:Text('Ready to explore',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontFamily:'DancingScript',fontSize:10,color:grey)))]),
    ])),
    const SizedBox(width:5),MouseRegion(cursor:SystemMouseCursors.click,child:GestureDetector(onTap:onTap,
      child:Container(width:52,height:66,decoration:BoxDecoration(color:const Color(0xFFF5F2ED),borderRadius:BorderRadius.circular(15)),
        child:const Icon(WayNorthIcons.bookOpenText,size:31,color:Color(0xFFB9A58D))))),
  ]));
}

class _NorthDarkSurface extends StatelessWidget {
  final Animation<double> animation;
  final String passage;
  final double progress;
  final VoidCallback onTap;

  const _NorthDarkSurface({
    required this.animation,
    required this.passage,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: const ValueKey('recent_discovery_surface'),
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              key: const ValueKey('recent_discovery_card_background'),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFFFFCFA)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFECE8E4), width: .8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x100F1720),
                    blurRadius: 18,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = constraints.maxWidth;
                  final waveWidth =
                      (cardWidth * .46).clamp(104.0, 126.0).toDouble();
                  final waveHeight =
                      (waveWidth * .76).clamp(78.0, 96.0).toDouble();
                  final discoveryTextWidth = (cardWidth - waveWidth - 48)
                      .clamp(78.0, 108.0)
                      .toDouble();
                  return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // The accent-aware Lottie scales with the card and remains
                  // clipped to its lower-right visual zone, clear of the text.
                  Positioned(
                    right: 7,
                    bottom: 5,
                    width: waveWidth,
                    height: waveHeight,
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: AnimatedBuilder(
                          animation: animation,
                          child: _accentLottieAsset(
                            'assets/animations/wave_accent.json',
                            key: const ValueKey('recent_discovery_lottie'),
                            accent: accent,
                            alignment: Alignment.bottomRight,
                          ),
                          builder: (context, child) => Opacity(
                            opacity: .88 + animation.value.clamp(0.0, 1.0) * .08,
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    width: waveWidth + 8,
                    height: 54,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              const Color(0xFFFFFCFA).withOpacity(0),
                              const Color(0xFFFFFCFA).withOpacity(.28),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 14, 14, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                color: accent.withOpacity(.13),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                WayNorthIcons.sparkle,
                                size: 10,
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 7),
                            const Expanded(
                              child: Text(
                                'RECENT DISCOVERY',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 8,
                                  letterSpacing: 1.05,
                                  fontWeight: FontWeight.w800,
                                  color: grey,
                                ),
                              ),
                            ),
                            Container(
                              width: 25,
                              height: 25,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F2EF),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                WayNorthIcons.arrowUpRight,
                                size: 13,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: discoveryTextWidth,
                          child: AnimatedSwitcher(
                            duration: (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
                                ? Duration.zero : const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) => FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, .10), end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                            child: Text(
                              passage,
                              key: ValueKey('recent_discovery_passage_$passage'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'CaacupeOne', fontSize: 15,
                                height: 1.08, fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: discoveryTextWidth,
                          child: Text(
                            'Continue exploring the Word',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'OpenSans',
                              fontSize: 8,
                              height: 1.25,
                              color: grey,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AnimatedSwitcher(
                              duration: (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
                                  ? Duration.zero : const Duration(milliseconds: 280),
                              transitionBuilder: (child, animation) => FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, .12), end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                              child: Text(
                                '${(progress * 100).round()}%',
                                key: ValueKey('recent_discovery_progress_${(progress * 100).round()}'),
                                style: const TextStyle(
                                  fontSize: 25, height: .92, letterSpacing: -1.1,
                                  fontWeight: FontWeight.w800, color: ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 2),
                              child: Text(
                                'daily rhythm',
                                style: TextStyle(
                                  fontSize: 7,
                                  fontWeight: FontWeight.w600,
                                  color: grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
                },
              ),
            ),
          ),
        ),
      );
  }
}

class _NorthCompanionComposition extends StatelessWidget {
  final BiblicalCharacter? character;
  final AnimationController portrait, interaction;
  final Animation<double> waveformAnimation;
  final VoidCallback onChoose, onExplore, onLove;
  final bool isLoved;
  final Animation<double> loveAnimation;
  final int characterCount;

  const _NorthCompanionComposition({
    required this.character,
    required this.portrait,
    required this.interaction,
    required this.waveformAnimation,
    required this.onChoose,
    required this.onExplore,
    required this.onLove,
    required this.isLoved,
    required this.loveAnimation,
    required this.characterCount,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final w = c.maxWidth;
    final h = c.maxHeight;
    final compact = w < 470 || h < 520;
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final nameSize = compact ? 25.0 : 29.0;
    // The portrait owns the upper visual zone. Waveform cards begin only
    // after that zone, so they never sit across the character artwork.
    final portraitWidth = w * (compact ? .57 : .61);
    final portraitHeight = h * (compact ? .36 : .42);
    final portraitTop = h * (compact ? .09 : .07);
    final waveTop = h * (compact ? .47 : .52) + 12.0;
    final waveHeight = (h * .13).clamp(68.0, 82.0);
    final storyBottom = h * .08;
    final metricHeight = h * .12;

    Widget wavePanel({
      required String title,
      required String descriptor,
      required String detail,
      required double phase,
      required double amplitude,
      required int variant,
    }) => _NorthGlass(
      radius: 16,
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
      tint: const Color(0xBFFFFFFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(title, maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 7.5, letterSpacing: .85,
                fontWeight: FontWeight.w800, color: grey))),
            const Icon(WayNorthIcons.waveform, size: 11, color: champagneRoseGold),
          ]),
          const SizedBox(height: 2),
          Text(descriptor, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700,
              color: ink)),
          const SizedBox(height: 5),
          Expanded(child: CustomPaint(
            key: ValueKey(title == 'LIFE & LEGACY'
              ? 'companion_legacy_waveform_primary'
              : 'companion_legacy_waveform_secondary'),
            painter: NorthDotWavePainter(animation: waveformAnimation,
              phaseOffset: phase, amplitudeScale: amplitude, variant: variant),
            child: const SizedBox.expand())),
          const SizedBox(height: 3),
          Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 7, color: grey)),
        ],
      ),
    );

    return Stack(key: const ValueKey('companion_glass_composition'), clipBehavior: Clip.none, children: [
      // A restrained editorial heading anchors the column while the portrait
      // remains an independent cut-out, never enclosed in a card or avatar.
      Positioned(
        left: 0, top: 4, width: w * .68,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR BIBLICAL COMPANION', style: TextStyle(
            fontSize: 8.5, letterSpacing: 1.45,
            fontWeight: FontWeight.w800, color: grey)),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: reducedMotion
                ? Duration.zero : const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .12), end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey('companion_identity_${character?.name}_${character?.role}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(character?.name ?? 'Your companion', maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'DMSans', fontSize: nameSize,
                    height: 1, fontWeight: FontWeight.w700,
                    letterSpacing: -.8, color: ink)),
                const SizedBox(height: 4),
                Text(character?.role ?? 'A guide through Scripture',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Caveat', fontSize: 15,
                    color: grey)),
              ],
            ),
          ),
        ]),
      ),

      if (character != null)
        Positioned(
          right: -w * .015, top: portraitTop,
          width: portraitWidth, height: portraitHeight,
          child: AnimatedBuilder(
            animation: Listenable.merge([portrait, interaction]),
            builder: (context, child) {
              final pulse = math.sin(interaction.value * math.pi);
              return Opacity(
                opacity: portrait.value.clamp(0.0, 1.0).toDouble(),
                child: Transform.translate(
                  offset: Offset(0, (1 - portrait.value) * 14 - pulse * 3),
                  child: Transform.scale(scale: 1 + pulse * .012, child: child),
                ),
              );
            },
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: const ValueKey('companion_portrait_anchor'),
                onTap: onChoose,
                child: AnimatedSwitcher(
                  duration: reducedMotion
                      ? Duration.zero : const Duration(milliseconds: 520),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.bottomCenter,
                    children: [...previous, if (current != null) current],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(.035, .015), end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Image.asset(
                    '$avatarRoot${character!.path}',
                    key: ValueKey('companion_portrait_${character!.path}'),
                    fit: BoxFit.contain, alignment: Alignment.bottomCenter,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ),
            ),
          ),
        ),

      // Compact factual metadata. Lifespan is shown only when the catalogue
      // records it; otherwise the UI states that Scripture does not record it.
      Positioned(
        left: 0, top: h * .185, width: w * .49,
        child: Wrap(spacing: 5, runSpacing: 5, children: [
          _NorthPill(icon: WayNorthIcons.clockCounterClockwise,
            text: character?.ageLine ?? 'Age not recorded in Scripture'),
          _NorthPill(icon: WayNorthIcons.bookOpen,
            text: character?.testament ?? 'Scripture'),
        ]),
      ),

      Positioned(
        right: 0, top: 0,
        child: Row(children: [
          AnimatedBuilder(
            animation: loveAnimation,
            builder: (context, child) {
              final t = loveAnimation.value;
              final painted = Color.lerp(ink, champagneRoseGold, isLoved ? t : 1 - t) ?? ink;
              return Transform.scale(
                scale: 1 + math.sin(t * math.pi) * .18,
                child: ClipOval(
                  child: BackdropFilter.grouped(
                    filter: ui.ImageFilter.blur(
                      sigmaX: _NorthGlassTokens.microBlur,
                      sigmaY: _NorthGlassTokens.microBlur,
                    ),
                    child: Material(
                      color: Colors.white.withOpacity(.42),
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onLove, customBorder: const CircleBorder(),
                        child: Container(width: 31, height: 31,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(.72),
                                Colors.white.withOpacity(.22),
                              ],
                            ),
                            border: Border.all(color: isLoved
                              ? champagneRoseGold.withOpacity(.65)
                              : Colors.white.withOpacity(.88))),
                          child: Center(child: WayNorthAnimatedIcon(
                        icon: isLoved ? WayNorthIcons.heartFill : WayNorthIcons.heart,
                        stateKey: isLoved,
                        size: 15,
                        color: painted,
                        reducedMotion: MediaQuery.maybeOf(context)?.disableAnimations ?? false,
                      )),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          _companionSmallCircle(WayNorthIcons.dotsThree),
        ]),
      ),

      // Two coordinated, non-quantitative dot visualizations echo the
      // reference's paired right-column waveforms. Captions describe story
      // and Scripture context; neither graphic represents invented data.
      Positioned(
        left: 0, right: 0, top: waveTop, height: waveHeight,
        child: KeyedSubtree(
          key: const ValueKey('companion_waveform_cards'),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: wavePanel(
            title: 'LIFE & LEGACY',
            descriptor: 'A life remembered in Scripture',
            detail: character?.ageReference.isNotEmpty == true
              ? 'Catalogue note · ${character!.ageReference}'
              : 'Narrative portrait · no lifespan metric',
            phase: .45, amplitude: .96, variant: 0)),
          const SizedBox(width: 8),
          Expanded(child: wavePanel(
            title: 'SCRIPTURE THREAD',
            descriptor: character?.testament ?? 'Biblical narrative',
            detail: character?.ageReference.isNotEmpty == true
              ? 'Related catalogue reference'
              : 'Explore the character’s biblical setting',
            phase: 2.1, amplitude: .78, variant: 1)),
          ]),
        ),
      ),

      // The story card follows the waveform pair with a clear visual gap,
      // retaining the original Explore action and leaving the portrait unobscured.
      Positioned(
        left: 0, right: 0, bottom: storyBottom + metricHeight + 9,
        child: _NorthGlass(
          radius: 17,
          padding: const EdgeInsets.fromLTRB(13, 9, 13, 9),
          tint: const Color(0xBFFFFFFF),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(WayNorthIcons.bookOpenText, size: 12, color: champagneRoseGold),
                const SizedBox(width: 6),
                const Expanded(child: Text('A STORY WORTH KNOWING',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'SmoochSans', fontSize: 10,
                    letterSpacing: 1, fontWeight: FontWeight.w800, color: grey))),
                TextButton(
                  onPressed: onExplore,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: const Text('Explore', style: TextStyle(
                    fontSize: 9, color: ink, fontWeight: FontWeight.w700)),
                ),
              ]),
              const Text(
                'Discover the people, places and moments woven through the Bible.',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'OpenSans', fontSize: 9.5,
                  height: 1.25, color: ink)),
            ],
          ),
        ),
      ),

      // A quiet floating state label signals the current companion context;
      // it is decorative and does not imply measured spiritual progress.
      Positioned(
        left: 0, top: h * .345,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: ink.withOpacity(.16),
                  blurRadius: 14, offset: const Offset(0, 5)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter.grouped(
                filter: ui.ImageFilter.blur(
                  sigmaX: _NorthGlassTokens.microBlur,
                  sigmaY: _NorthGlassTokens.microBlur,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        ink.withOpacity(.82),
                        deepTaupe.withOpacity(.76),
                        const Color(0xFF554139).withOpacity(.84),
                      ],
                    ),
                    border: Border.all(color: Colors.white.withOpacity(.46)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(WayNorthIcons.sparkle, size: 10, color: white),
                    SizedBox(width: 5),
                    Text('COMPANION SELECTED', style: TextStyle(
                      fontFamily: 'OpenSans', fontSize: 7,
                      letterSpacing: .45, fontWeight: FontWeight.w700, color: white)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),

      // Transparent metric surfaces carry only catalogue and Bible facts.
      Positioned(
        left: 0, right: 0, bottom: 0, height: metricHeight,
        child: Row(children: [
          Expanded(child: _NorthGlass(
            radius: 16,
            padding: const EdgeInsets.fromLTRB(12, 8, 10, 7),
            tint: const Color(0xBFFFFFFF),
            child: Row(children: [
              Container(width: 30, height: 30,
                decoration: BoxDecoration(color: champagneRoseGold.withOpacity(.10),
                  borderRadius: BorderRadius.circular(10)),
                child: const Icon(WayNorthIcons.userFocus,
                  size: 16, color: champagneRoseGold)),
              const SizedBox(width: 9),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$characterCount', style: const TextStyle(
                    fontSize: 23, height: 1, fontWeight: FontWeight.w800,
                    color: ink)),
                  const SizedBox(height: 3),
                  const Text('PORTRAIT RECORDS', maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 6.5, letterSpacing: .55,
                      fontWeight: FontWeight.w800, color: grey)),
                ],
              )),
            ]),
          )),
          const SizedBox(width: 8),
          Expanded(child: _NorthGlass(
            radius: 16,
            padding: const EdgeInsets.fromLTRB(12, 8, 10, 7),
            tint: const Color(0xBFFFFFFF),
            child: Row(children: [
              Container(width: 30, height: 30,
                decoration: BoxDecoration(color: const Color(0xFF8B9B83)
                  .withOpacity(.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(WayNorthIcons.bookOpen,
                  size: 16, color: Color(0xFF71866A))),
              const SizedBox(width: 9),
              const Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('66', style: TextStyle(fontSize: 23, height: 1,
                    fontWeight: FontWeight.w800, color: ink)),
                  SizedBox(height: 3),
                  Text('BOOKS IN THE BIBLE', maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 6.5, letterSpacing: .45,
                      fontWeight: FontWeight.w800, color: grey)),
                ],
              )),
            ]),
          )),
        ]),
      ),
    ]);
  });
}

class _NorthPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _NorthPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => _NorthGlass(
    radius: 20,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    tint: const Color(0xAFFFFFFF),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 10, color: grey),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(
        fontSize: 7, color: ink, fontWeight: FontWeight.w600)),
    ]),
  );
}

class NorthDotWavePainter extends CustomPainter {
  /// Shared reference-style dot-matrix renderer used by the main study surface
  /// and both companion strips. `phaseOffset` and `variant` let each instance
  /// have a related, but not duplicated, silhouette.
  final Animation<double> animation;
  final bool dark;
  final double phaseOffset;
  final double amplitudeScale;
  final int variant;

  NorthDotWavePainter({
    required this.animation,
    this.dark = false,
    this.phaseOffset = 0,
    this.amplitudeScale = 1,
    this.variant = 0,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final color = dark ? softMetallicGold : champagneRoseGold;
    final phase = animation.value * math.pi * 2;
    final compact = size.height < 25;
    final rows = (size.height / (compact ? 3.3 : 4.35))
        .floor()
        .clamp(compact ? 4 : 8, compact ? 6 : 13)
        .toInt();
    final horizontalStep = compact ? 3.65 : 4.65;
    final columns = (size.width / horizontalStep).floor().clamp(12, 260).toInt();
    final dx = size.width / (columns - 1);
    final dy = size.height / (rows + .35);
    final dotRadius = compact ? .82 : 1.12;
    final baseRows = compact ? 2.0 : 3.0;
    final opacity = dark ? .94 : .88;

    // Uneven Gaussian clusters create the broken, organic peak silhouette in
    // the supplied reference. The fixed profile is deterministic at rest.
    final peakPositions = variant == 1
        ? const [.08, .27, .48, .69, .91]
        : const [.055, .19, .335, .49, .645, .805, .94];
    final peakHeights = variant == 1
        ? const [.55, .88, .63, .96, .58]
        : const [.62, .92, .70, 1.0, .68, .87, .58];
    final peakWidths = variant == 1
        ? const [.055, .075, .065, .082, .055]
        : const [.042, .058, .052, .067, .052, .061, .043];

    final dots = Paint()..color = color.withOpacity(opacity);
    for (var column = 0; column < columns; column++) {
      final xNorm = column / (columns - 1);
      var envelope = 0.0;
      for (var peak = 0; peak < peakPositions.length; peak++) {
        final distance = (xNorm - peakPositions[peak]) / peakWidths[peak];
        envelope += peakHeights[peak] * math.exp(-.5 * distance * distance);
      }

      // A quiet rolling modulation and deterministic fine-grain variation
      // keep the peaks from reading as perfectly smooth computer curves.
      final texture = .075 * math.sin(column * .73 + phaseOffset) +
          .045 * math.sin(column * .217 + 1.8 + phaseOffset);
      final motion = .035 * math.sin(xNorm * math.pi * 5 - phase + phaseOffset);
      final broadRhythm = .10 + .075 * (math.sin(xNorm * math.pi * 2.1 + .8) + 1);
      final normalizedHeight = (baseRows +
              (envelope + texture + motion + broadRhythm) *
                  (rows - baseRows) * amplitudeScale)
          .clamp(baseRows, rows.toDouble())
          .toDouble();
      final columnHeight = normalizedHeight.floor();
      final fractionalTop = normalizedHeight - columnHeight;

      for (var row = 0; row < rows; row++) {
        final fromBottom = row + 1;
        if (fromBottom > columnHeight + (fractionalTop > .55 ? 1 : 0)) {
          continue;
        }

        // The bottom three rows stay dense and continuous; upper rows become
        // slightly porous, like the individual dots in the reference image.
        final upperRow = fromBottom > (compact ? 2 : 3);
        final grain = math.sin(column * 12.9898 + fromBottom * 78.233 + variant * 19.17);
        if (upperRow && grain > .91 + (fromBottom * .003)) continue;

        final y = size.height - fromBottom * dy;
        final rowOpacity = upperRow ? opacity * (1 - (fromBottom / rows) * .12) : opacity;
        dots.color = color.withOpacity(rowOpacity);
        canvas.drawCircle(Offset(column * dx, y), dotRadius, dots);
      }
    }

    // A fine baseline anchors the lowest row without turning the graphic into
    // a line chart. It remains visible through the small gaps between dots.
    final baseline = Paint()
      ..color = color.withOpacity(dark ? .34 : .27)
      ..strokeWidth = .65;
    final baselineY = size.height - dy * .42;
    canvas.drawLine(Offset(0, baselineY), Offset(size.width, baselineY), baseline);
  }

  @override
  bool shouldRepaint(covariant NorthDotWavePainter old) =>
      old.animation != animation ||
      old.dark != dark ||
      old.phaseOffset != phaseOffset ||
      old.amplitudeScale != amplitudeScale ||
      old.variant != variant;
}

class _TopBar extends StatefulWidget {
  final bool desktop;
  final VoidCallback onProfile, onSearch, onMenu, onNotifications;
  const _TopBar({required this.desktop, required this.onProfile,
    required this.onSearch, required this.onMenu, required this.onNotifications});
  @override State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> with SingleTickerProviderStateMixin {
  late final AnimationController _bell = AnimationController(vsync: this,
    duration: const Duration(milliseconds: 560));
  Timer? _ambientBell;
  @override void initState() {
    super.initState();
    _ambientBell = Timer.periodic(const Duration(seconds: 17), (_) {
      if (mounted && !_bell.isAnimating) _bell.forward(from: 0);
    });
  }
  @override void dispose() { _ambientBell?.cancel(); _bell.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Row(children:[
    SizedBox(width:widget.desktop?38:34,height:widget.desktop?38:34,
      child:_accentLottieAsset(
        'assets/animations/church_accent.json',
        key: const ValueKey('topbar_accent_lottie'),
        accent: accent,
      )),
    const SizedBox(width:8),
    const Text('WAY/NORTH',style:TextStyle(fontSize:12,
      fontWeight:FontWeight.w800,letterSpacing:1.2,color:ink)),
    const Spacer(),
    if (widget.desktop) MouseRegion(cursor:SystemMouseCursors.click,
      child:GestureDetector(onTap:widget.onSearch,child:Container(width:250,height:38,
        padding:const EdgeInsets.symmetric(horizontal:13),
        decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(20),
          boxShadow:[BoxShadow(color:ink.withOpacity(.025),blurRadius:12,offset:const Offset(0,3))],
          border:Border.all(color:const Color(0xFFECECE9))),
        child:const Row(children:[Icon(WayNorthIcons.magnifyingGlass,size:16,color:grey),
          SizedBox(width:9),Expanded(child:Text('Search Scripture',style:TextStyle(fontSize:10,color:grey)))])))),
    if (widget.desktop) const SizedBox(width:12),
    _PremiumTopButton(tooltip:'Notifications', onTap:(){_bell.forward(from:0);widget.onNotifications();},
      child:AnimatedBuilder(animation:_bell,builder:(context,child){
        final t=_bell.value;
        final angle=math.sin(t*math.pi*6)*(1-t)*.23;
        return Transform.rotate(angle:angle,child:Transform.translate(
          offset:Offset(math.sin(t*math.pi*12)*(1-t)*1.8,0),child:child));
      },child:const Icon(WayNorthIcons.bellRinging,size:17,color:ink))),
    const SizedBox(width:8),
    _PremiumTopButton(tooltip:'WAY/NORTH menu',onTap:widget.onMenu,
      child:const Icon(WayNorthIcons.dotsThree,size:19,color:ink)),
    const SizedBox(width:8),
    Tooltip(message:'Your profile',child:InkWell(onTap:widget.onProfile,
      borderRadius:BorderRadius.circular(22),child:Container(width:34,height:34,
        decoration:BoxDecoration(shape:BoxShape.circle,color:white,
          border:Border.all(color:const Color(0xFFE5E3DF),width:1),
          boxShadow:[BoxShadow(color:ink.withOpacity(.07),blurRadius:12,offset:const Offset(0,3))]),
        child:const Center(child:Icon(WayNorthIcons.userCircle,size:25,color:ink))))),
  ]);
  }
}

class _PremiumTopButton extends StatefulWidget {
  final String tooltip; final VoidCallback onTap; final Widget child;
  const _PremiumTopButton({required this.tooltip,required this.onTap,required this.child});
  @override State<_PremiumTopButton> createState()=>_PremiumTopButtonState();
}
class _PremiumTopButtonState extends State<_PremiumTopButton> {
  bool _hover=false;
  @override Widget build(BuildContext context)=>MouseRegion(
    cursor:SystemMouseCursors.click,onEnter:(_)=>setState(()=>_hover=true),
    onExit:(_)=>setState(()=>_hover=false),child:Tooltip(message:widget.tooltip,
      child:Material(color:Colors.transparent,child:InkWell(onTap:widget.onTap,
        customBorder:const CircleBorder(),child:AnimatedContainer(duration:const Duration(milliseconds:180),
          width:34,height:34,decoration:BoxDecoration(shape:BoxShape.circle,
            color:_hover?champagneRoseGoldTint:white,border:Border.all(color:_hover?champagneRoseGold.withOpacity(.25):const Color(0xFFECECE9)),
            boxShadow:[BoxShadow(color:ink.withOpacity(_hover ? .07 : .035),blurRadius:12,offset:const Offset(0,3))]),
          child:Center(child:widget.child))))));
}

class _ScriptureSearchLayer extends StatefulWidget {
  final ValueChanged<String> onOpenPassage;
  const _ScriptureSearchLayer({required this.onOpenPassage});
  @override State<_ScriptureSearchLayer> createState()=>_ScriptureSearchLayerState();
}
class _ScriptureSearchLayerState extends State<_ScriptureSearchLayer> {
  final _controller=TextEditingController();
  final _focus=FocusNode();
  String _query='';
  static final List<String> _history = <String>[];
  static const _verses=<({String ref,String text,String tags})>[
    (ref:'Genesis 1:1',text:'In the beginning God created the heaven and the earth.',tags:'beginning creation heaven earth'),
    (ref:'Psalm 23:1',text:'The Lord is my shepherd; I shall not want.',tags:'lord shepherd provision care'),
    (ref:'Psalm 46:1',text:'God is our refuge and strength, a very present help in trouble.',tags:'refuge strength help trouble'),
    (ref:'Proverbs 3:5–6',text:'Trust in the Lord with all thine heart; and lean not unto thine own understanding.',tags:'trust heart understanding direction'),
    (ref:'Isaiah 41:10',text:'Fear thou not; for I am with thee: be not dismayed; for I am thy God.',tags:'fear courage presence strength'),
    (ref:'Jeremiah 29:11',text:'For I know the thoughts that I think toward you, saith the Lord, thoughts of peace, and not of evil.',tags:'hope future peace plans'),
    (ref:'Matthew 5:9',text:'Blessed are the peacemakers: for they shall be called the children of God.',tags:'peace peacemakers'),
    (ref:'Matthew 6:33',text:'But seek ye first the kingdom of God, and his righteousness; and all these things shall be added unto you.',tags:'seek kingdom priority righteousness'),
    (ref:'Matthew 11:28',text:'Come unto me, all ye that labour and are heavy laden, and I will give you rest.',tags:'rest weary burden comfort'),
    (ref:'John 3:16',text:'For God so loved the world, that he gave his only begotten Son.',tags:'love world salvation son'),
    (ref:'John 14:6',text:'Jesus saith unto him, I am the way, the truth, and the life.',tags:'jesus way truth life'),
    (ref:'Romans 8:28',text:'And we know that all things work together for good to them that love God.',tags:'good love purpose'),
    (ref:'Philippians 4:6–7',text:'Be careful for nothing; but in every thing by prayer and supplication let your requests be made known unto God.',tags:'anxiety prayer peace'),
    (ref:'Philippians 4:13',text:'I can do all things through Christ which strengtheneth me.',tags:'strength christ courage'),
    (ref:'2 Timothy 1:7',text:'For God hath not given us the spirit of fear; but of power, and of love, and of a sound mind.',tags:'fear power love mind'),
    (ref:'1 Corinthians 13:4',text:'Charity suffereth long, and is kind; charity envieth not.',tags:'love patience kindness'),
  ];
  List<({String ref,String text,String tags})> get _results {
    final raw=_query.trim().toLowerCase(); if(raw.isEmpty)return const [];
    final phrase=raw.length>1 && raw.startsWith('"') && raw.endsWith('"');
    final q=phrase?raw.substring(1,raw.length-1):raw;
    final terms=q.split(RegExp(r'\s+')).where((e)=>e.length>1).toList();
    final all=<({String ref,String text,String tags})>[..._verses,
      ..._BibleVerseCarouselState._library.map((v)=>(ref:v.reference,text:v.text,tags:v.text.toLowerCase()))];
    return all.where((v){final hay='${v.ref} ${v.text} ${v.tags}'.toLowerCase();
      return phrase?hay.contains(q):terms.every((term)=>hay.contains(term));}).toList();
  }
  @override void initState(){super.initState();WidgetsBinding.instance.addPostFrameCallback((_)=>_focus.requestFocus());}
  @override void dispose(){_controller.dispose();_focus.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Center(child:Material(color:Colors.transparent,
    child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:650,maxHeight:690),
      child:Container(margin:const EdgeInsets.all(22),decoration:BoxDecoration(
        color:const Color(0xFFF9F9F7).withOpacity(MediaQuery.sizeOf(context).width >= 850 ? .78 : .97),borderRadius:BorderRadius.circular(28),
        border:Border.all(color:white.withOpacity(.9),width:1.3),
        boxShadow:[BoxShadow(color:ink.withOpacity(.2),blurRadius:55,offset:const Offset(0,24))]),
        child:ClipRRect(borderRadius:BorderRadius.circular(28),child:BackdropFilter(
          filter:ui.ImageFilter.blur(sigmaX:MediaQuery.sizeOf(context).width >= 850 ? 18 : 0,sigmaY:MediaQuery.sizeOf(context).width >= 850 ? 18 : 0),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
          Padding(padding:const EdgeInsets.fromLTRB(24,22,18,16),child:Row(children:[
            Container(width:42,height:42,decoration:BoxDecoration(color:champagneRoseGoldTint,borderRadius:BorderRadius.circular(14)),
              child:const Icon(WayNorthIcons.bookOpen,color:champagneRoseGold,size:21)),
            const SizedBox(width:13),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('EXPLORE THE WORD',style:TextStyle(fontSize:9,letterSpacing:1.7,fontWeight:FontWeight.w800,color:grey)),
              SizedBox(height:3),Text('Search Scripture',style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:ink,letterSpacing:-.5)),
            ])),IconButton(tooltip:'Close',onPressed:()=>Navigator.pop(context),icon:const Icon(WayNorthIcons.x,color:grey)),
          ])),
          Padding(padding:const EdgeInsets.symmetric(horizontal:24),child:Container(height:54,
            decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(16),
              border:Border.all(color:_focus.hasFocus?champagneRoseGold.withOpacity(.55):const Color(0xFFE8E7E3)),
              boxShadow:[BoxShadow(color:ink.withOpacity(.025),blurRadius:12,offset:const Offset(0,3))]),
            child:Row(children:[const SizedBox(width:16),const Icon(WayNorthIcons.magnifyingGlass,color:champagneRoseGold,size:20),
              const SizedBox(width:11),Expanded(child:TextField(controller:_controller,focusNode:_focus,
                onChanged:(v)=>setState(()=>_query=v),onSubmitted:_submitSearch,
                textInputAction:TextInputAction.search,style:const TextStyle(fontSize:14,color:ink),
                decoration:const InputDecoration(border:InputBorder.none,hintText:'Try “love”, “courage”, “peace” or John 3:16',hintStyle:TextStyle(fontSize:12,color:Color(0xFFAAA9A4))))),
              if(_query.isNotEmpty)IconButton(onPressed:(){_controller.clear();setState(()=>_query='');_focus.requestFocus();},icon:const Icon(WayNorthIcons.x,size:17,color:grey)),
            ]))),
          const SizedBox(height:18),
          Expanded(child:_query.trim().isEmpty?Padding(padding:const EdgeInsets.fromLTRB(24,0,24,20),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              const Text('A PLACE TO BEGIN',style:TextStyle(fontSize:9,letterSpacing:1.4,fontWeight:FontWeight.w800,color:grey)),
              const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:[
                _SearchSuggestion('Love',WayNorthIcons.heart,_setQuery),
                _SearchSuggestion('Faith',WayNorthIcons.sparkle,_setQuery),
                _SearchSuggestion('Courage',WayNorthIcons.shield,_setQuery),
                _SearchSuggestion('Peace',WayNorthIcons.plant,_setQuery),
                _SearchSuggestion('Wisdom',WayNorthIcons.lightbulb,_setQuery),
                _SearchSuggestion('John 3:16',WayNorthIcons.bookmarkSimple,_setQuery),
              ]),
              if (_history.isNotEmpty) ...[
                const SizedBox(height:18),
                const Text('RECENT SEARCHES',style:TextStyle(fontSize:9,letterSpacing:1.3,fontWeight:FontWeight.w800,color:grey)),
                const SizedBox(height:8),
                Wrap(spacing:7,runSpacing:7,children:_history.take(5).map((term)=>ActionChip(avatar:const Icon(WayNorthIcons.clockCounterClockwise,size:13,color:grey),label:Text(term,style:const TextStyle(fontSize:10)),onPressed:()=>_setQuery(term),backgroundColor:white)).toList()),
              ],
              const SizedBox(height:23),
              Container(width:double.infinity,padding:const EdgeInsets.all(17),decoration:BoxDecoration(
                color:const Color(0xFFF1F0ED),borderRadius:BorderRadius.circular(18)),
                child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Icon(WayNorthIcons.lightbulb,color:champagneRoseGold,size:18),SizedBox(width:11),
                  Expanded(child:Text('Search by a Bible reference, a word, a phrase or a theme. Try a question such as “What does Scripture say about forgiveness?”',style:TextStyle(fontSize:11,height:1.5,color:grey))),
                ])),const Spacer(),
                const Text('SUGGESTED PASSAGES',style:TextStyle(fontSize:9,letterSpacing:1.3,fontWeight:FontWeight.w800,color:grey)),
                const SizedBox(height:9),_PassageResult(ref:'Psalm 23:1',text:'The Lord is my shepherd; I shall not want.',onTap:()=>_openResult('Psalm 23:1')),
                _PassageResult(ref:'Philippians 4:13',text:'I can do all things through Christ which strengtheneth me.',onTap:()=>_openResult('Philippians 4:13')),
              ])):
            _results.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
              const Icon(WayNorthIcons.magnifyingGlassPlus,size:38,color:Color(0xFFB8B5AF)),const SizedBox(height:12),
              Text('No matches in the quick index for “$_query”.',textAlign:TextAlign.center,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:ink)),
              const SizedBox(height:6),const Text('Try a shorter keyword or enter a passage reference.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:grey)),
            ]))):ListView.separated(padding:const EdgeInsets.fromLTRB(24,0,24,18),
              itemCount:_results.length,itemBuilder:(context,i)=>_PassageResult(ref:_results[i].ref,text:_results[i].text,onTap:()=>_openResult(_results[i].ref)),
              separatorBuilder:(_,__)=>const SizedBox(height:8))),
          Padding(padding:const EdgeInsets.fromLTRB(24,0,24,18),child:Row(children:[
            const Icon(WayNorthIcons.info,size:13,color:grey),const SizedBox(width:6),
            const Expanded(child:Text('Quick index · KJV sample passages',style:TextStyle(fontSize:9,color:grey))),
            TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Close',style:TextStyle(color:champagneRoseGold))),
          ])),
        ])),
      ),
    ))));
  void _openResult(String reference) { Navigator.pop(context); widget.onOpenPassage(reference); }
  void _submitSearch(String value) {
    final q=value.trim();
    if(q.isNotEmpty){_history.remove(q);_history.insert(0,q);if(_history.length>8)_history.removeLast();}
    setState(()=>_query=q);
  }
  void _setQuery(String value){_controller.text=value;_submitSearch(value);}
}

class _SearchSuggestion extends StatelessWidget {
  final String label;final IconData icon;final ValueChanged<String> onTap;
  const _SearchSuggestion(this.label,this.icon,this.onTap);
  @override Widget build(BuildContext context)=>ActionChip(avatar:Icon(icon,size:14,color:champagneRoseGold),
    label:Text(label,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:ink)),
    backgroundColor:white,side:const BorderSide(color:Color(0xFFEAE8E4)),
    onPressed:()=>onTap(label));
}
class _PassageResult extends StatelessWidget {
  final String ref,text; final VoidCallback? onTap;
  const _PassageResult({required this.ref,required this.text,this.onTap});
  @override Widget build(BuildContext context)=>Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Container(padding:const EdgeInsets.all(13),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xFFECEBE7))),
    child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Container(width:29,height:29,decoration:BoxDecoration(color:champagneRoseGoldTint,borderRadius:BorderRadius.circular(9)),
        child:const Icon(WayNorthIcons.bookOpen,size:14,color:champagneRoseGold)),const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(ref,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:ink)),
        const SizedBox(height:4),Text(text,style:const TextStyle(fontSize:10,height:1.4,color:grey)),
      ])),const Icon(WayNorthIcons.arrowUpRight,size:14,color:grey),
    ]))));
}

class _WayNorthCommandMenu extends StatelessWidget {
  final ValueChanged<String> onSelect;const _WayNorthCommandMenu({required this.onSelect});
  Widget _entry(BuildContext context, int order, {required IconData icon, required String title,
    required String subtitle, required VoidCallback onTap}) {
    final entry = _MenuEntry(icon: icon, title: title, subtitle: subtitle, onTap: onTap);
    if (MediaQuery.sizeOf(context).width < 850) return entry;
    return WayNorthDesktopReveal(
      delay: Duration(milliseconds: 35 * order),
      duration: WayNorthMotion.surface,
      offset: const Offset(0, .012),
      child: entry,
    );
  }
  @override Widget build(BuildContext context)=>Dialog(backgroundColor:Colors.transparent,
    elevation:0,insetPadding:const EdgeInsets.symmetric(horizontal:22,vertical:24),
    child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:390),child:ClipRRect(
      borderRadius:BorderRadius.circular(25),child:BackdropFilter(
      filter:ui.ImageFilter.blur(sigmaX:18,sigmaY:18),child:Container(
      padding:const EdgeInsets.fromLTRB(15,16,15,14),decoration:BoxDecoration(
        color:const Color(0xFFF9F9F7).withOpacity(.78),borderRadius:BorderRadius.circular(25),
        border:Border.all(color:white.withOpacity(.88),width:1.2),boxShadow:[BoxShadow(color:ink.withOpacity(.2),blurRadius:40,offset:const Offset(0,18))]),
      child:Column(mainAxisSize:MainAxisSize.min,children:[
        Padding(padding:const EdgeInsets.fromLTRB(7,2,5,13),child:Row(children:[
          Container(width:38,height:38,decoration:BoxDecoration(color:ink,borderRadius:BorderRadius.circular(13)),
            child:const Icon(WayNorthIcons.compass,color:white,size:19)),const SizedBox(width:11),
          const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('YOUR WAY/NORTH',style:TextStyle(fontSize:9,letterSpacing:1.5,fontWeight:FontWeight.w800,color:grey)),
            SizedBox(height:3),Text('A little more to explore',style:TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:ink)),
          ])),IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(WayNorthIcons.x,color:grey)),
        ])),
        _entry(context, 0, icon:WayNorthIcons.bookOpenText,title:'Reading rhythm',subtitle:'Your progress, streak and next chapter',onTap:()=>onSelect('Reading rhythm')),
        _entry(context, 1, icon:WayNorthIcons.bookmarks,title:'Saved passages',subtitle:'Return to words worth keeping',onTap:()=>onSelect('Saved passages')),
        _entry(context, 2, icon:WayNorthIcons.heart,title:'Your companion',subtitle:'Choose who walks alongside you',onTap:()=>onSelect('Choose your companion')),
        _entry(context, 3, icon:WayNorthIcons.palette,title:'Appearance & ambience',subtitle:'Make your study space feel like yours',onTap:()=>onSelect('Appearance & ambience')),
        _entry(context, 4, icon:WayNorthIcons.magnifyingGlass,title:'Search Scripture',subtitle:'Find a passage, word or theme',onTap:()=>onSelect('Search Scripture')),
        _entry(context, 5, icon:WayNorthIcons.chartLine,title:'Biblical timeline',subtitle:'Follow the story across generations',onTap:()=>onSelect('Biblical Timeline')),
        _entry(context, 6, icon:WayNorthIcons.globe,title:'Scripture explorer',subtitle:'Places, journeys and geography',onTap:()=>onSelect('Scripture Explorer')),
        _entry(context, 7, icon:WayNorthIcons.chartLineUp,title:'Reading insights',subtitle:'See your rhythm and progress',onTap:()=>onSelect('Reading Insights')),
        _entry(context, 8, icon:WayNorthIcons.sparkle,title:'Daily Scripture',subtitle:'A verse and reflection for today',onTap:()=>onSelect('Daily Scripture')),
        _entry(context, 9, icon:WayNorthIcons.lightning,title:'Quick actions',subtitle:'Shortcuts to your everyday tools',onTap:()=>onSelect('Quick Actions')),
        const SizedBox(height:9),Container(height:1,color:const Color(0xFFECEAE6)),
        Padding(padding:const EdgeInsets.fromLTRB(7,10,7,1),child:Row(children:[
          const Icon(WayNorthIcons.lightbulb,size:14,color:champagneRoseGold),const SizedBox(width:7),
          const Expanded(child:Text('Keep exploring. There is always more in the Word.',style:TextStyle(fontSize:9,color:grey))),
          TextButton(onPressed:()=>onSelect('Help & guidance'),child:const Text('Help',style:TextStyle(fontSize:10,color:champagneRoseGold))),
        ])),
      ]),
    )))));
}
class _MenuEntry extends StatefulWidget {
  final IconData icon;final String title,subtitle;final VoidCallback onTap;
  const _MenuEntry({required this.icon,required this.title,required this.subtitle,required this.onTap});
  @override State<_MenuEntry> createState()=>_MenuEntryState();
}
class _MenuEntryState extends State<_MenuEntry>{bool hover=false;
  @override Widget build(BuildContext context)=>MouseRegion(cursor:SystemMouseCursors.click,
    onEnter:(_)=>setState(()=>hover=true),onExit:(_)=>setState(()=>hover=false),
    child:AnimatedContainer(duration:const Duration(milliseconds:160),margin:const EdgeInsets.symmetric(vertical:3),
      decoration:BoxDecoration(color:hover?champagneRoseGoldTint:Colors.transparent,borderRadius:BorderRadius.circular(14)),
      child:Material(color:Colors.transparent,borderRadius:BorderRadius.circular(14),child:ListTile(dense:true,contentPadding:const EdgeInsets.symmetric(horizontal:9,vertical:1),
        leading:Container(width:35,height:35,decoration:BoxDecoration(color:hover?white:const Color(0xFFF0EFEC),borderRadius:BorderRadius.circular(11)),
          child:Icon(widget.icon,size:17,color:hover?champagneRoseGold:ink)),
        title:Text(widget.title,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:ink)),
        subtitle:Text(widget.subtitle,style:const TextStyle(fontSize:9,color:grey)),
        trailing:const Icon(WayNorthIcons.caretRight,size:17,color:grey),onTap:widget.onTap))));
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();
  @override
  Widget build(BuildContext context) {
    const days=[('Mon','10'),('Tue','11'),('Wed','12'),('Thu','13'),('Fri','14')];
    return Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,
      children:List.generate(days.length,(i){
        final selected=i==2;
        return Column(children:[
          Text(days[i].$1,style:TextStyle(fontSize:13,
            color:selected?ink:const Color(0xFF9A9A9A),
            fontWeight:selected?FontWeight.w700:FontWeight.w400)),
          const SizedBox(height:2),
          Text(days[i].$2,style:TextStyle(fontSize:selected?29:25,
            color:selected?ink:const Color(0xFF777777),
            fontWeight:selected?FontWeight.w500:FontWeight.w300)),
        ]);
      }));
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector();
  @override
  Widget build(BuildContext context)=>Center(child:Container(
    padding:const EdgeInsets.all(4),
    decoration:BoxDecoration(color:const Color(0xFFEDEDEB),
      borderRadius:BorderRadius.circular(30)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
      const Padding(padding:EdgeInsets.symmetric(horizontal:15,vertical:8),
        child:Text('Reading',style:TextStyle(fontSize:13,color:grey))),
      Container(padding:const EdgeInsets.symmetric(horizontal:17,vertical:9),
        decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(.04),blurRadius:8)]),
        child:const Text('Study',style:TextStyle(fontSize:13,
          color:ink,fontWeight:FontWeight.w700))),
    ]),
  ));
}

class _MobileMetricCard extends StatelessWidget {
  final IconData icon; final String title,value;
  const _MobileMetricCard({required this.icon,required this.title,required this.value});
  @override
  Widget build(BuildContext context)=>Container(
    height:130,padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(25),
      boxShadow:[BoxShadow(color:Colors.black.withOpacity(.025),blurRadius:12)]),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Icon(icon,size:23,color:const Color(0xFF555555)),
      const SizedBox(height:12),
      Text(title,style:const TextStyle(fontSize:12,color:grey)),
      const SizedBox(height:3),
      Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:ink)),
    ]),
  );
}

class _DailyReadingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>_SoftCard(child:Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Text('Reading',style:TextStyle(fontSize:14,
        fontWeight:FontWeight.w700,color:ink)),Spacer(),
        Text('—',style:TextStyle(fontSize:12,color:grey))]),
      const SizedBox(height:7),
      const Row(children:[Icon(WayNorthIcons.circle,size:7,color:green),
        SizedBox(width:5),Expanded(child:Text('Ready when you are',
          maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:10,color:grey)))]),
      const SizedBox(height:5),
      const Text('Begin today',style:TextStyle(fontSize:24,
        letterSpacing:-1,fontWeight:FontWeight.w500,color:ink)),
      const Spacer(),
      SizedBox(height:45,child:CustomPaint(
        painter:MiniBarPainter(values:[.25,.48,.34,.72,.42,.6,.35,.8,.54,.7]),
        child:const SizedBox.expand())),
    ],
  ));
}

class _DailyCharacterCard extends StatelessWidget {
  final BiblicalCharacter? character; final VoidCallback onTap;
  const _DailyCharacterCard({required this.character,required this.onTap});
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(25),
    child:_SoftCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Character focus',style:TextStyle(fontSize:14,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:8),
      Expanded(child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,
          mainAxisAlignment:MainAxisAlignment.center,children:[
            Text(character?.name??'Adam',maxLines:1,
              overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:18,
                fontWeight:FontWeight.w700,color:ink)),
            const SizedBox(height:2),
            Text(character?.role??'First man',maxLines:1,
              overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:10,color:grey)),
            const SizedBox(height:4),
            const Text('Change  ↗',style:TextStyle(fontSize:10,
              color:champagneRoseGold,fontWeight:FontWeight.w700)),
          ])),
        if(character!=null)Expanded(child:Image.asset('$avatarRoot${character!.path}',
          fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(WayNorthIcons.user,color:grey))),
      ])),
    ])));
}

class _MobileBottomCard extends StatelessWidget {
  final BiblicalCharacter? character; final VoidCallback onTap;
  const _MobileBottomCard({required this.character,required this.onTap});
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(24),
    child:Container(padding:const EdgeInsets.all(17),
      decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24)),
      child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,
          mainAxisAlignment:MainAxisAlignment.center,children:[
            const Text('YOUR COMPANION',style:TextStyle(fontSize:9,
              letterSpacing:1.4,fontWeight:FontWeight.w700,color:grey)),
            const SizedBox(height:5),
            Text(character?.name??'Choose a character',style:const TextStyle(
              fontSize:18,fontWeight:FontWeight.w700,color:ink)),
            Text(character?.ageLine??'Explore the biblical character collection',
              maxLines:2,style:const TextStyle(fontSize:10,color:grey)),
          ])),
        const Icon(WayNorthIcons.arrowRight,color:champagneRoseGold,size:21),
      ]),
    ));
}

class _SoftCard extends StatelessWidget {
  final Widget child; const _SoftCard({required this.child});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(25),
      boxShadow:[BoxShadow(color:Colors.black.withOpacity(.025),blurRadius:12)]),
    child:child);
}

class _DesktopCharacterPanel extends StatelessWidget {
  final BiblicalCharacter? character;
  final AnimationController portrait;
  final AnimationController interaction;
  final AnimationController animation;
  final VoidCallback onChoose;
  const _DesktopCharacterPanel({required this.character,
    required this.portrait, required this.interaction,
    required this.animation, required this.onChoose});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.88),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(.9), width: 1.2),
          boxShadow: [BoxShadow(color: ink.withOpacity(.045), blurRadius: 28,
            offset: const Offset(0, 10))],
        ),
        child: Stack(children: [
          Positioned(left: 22, top: 20, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('YOUR BIBLICAL COMPANION', style: TextStyle(fontSize: 9,
                letterSpacing: 1.6, fontWeight: FontWeight.w700, color: grey)),
              const SizedBox(height: 7),
              Text(character?.name ?? 'Adam', style: const TextStyle(fontSize: 27,
                fontWeight: FontWeight.w700, color: ink)),
              Text(character?.role ?? 'The first man', style: const TextStyle(fontSize: 10, color: grey)),
            ])),
          Positioned(right: 8, top: 10, child: IconButton(
            tooltip: 'Choose this companion',
            onPressed: onChoose, icon: const Icon(WayNorthIcons.heart, size: 19, color: ink))),
          Positioned(right: -8, top: 54, bottom: 136, width: 440,
            child: AnimatedBuilder(animation: Listenable.merge([portrait, interaction]),
              builder: (context, child) {
                final tap = math.sin(interaction.value * math.pi);
                return Transform.translate(
                  offset: Offset(0, (1 - portrait.value) * 25 - tap * 13),
                  child: Transform.rotate(
                    angle: tap * .035,
                    child: Transform.scale(
                      scale: 1 + tap * .075,
                      child: Opacity(opacity: portrait.value.clamp(0.0, 1.0).toDouble(), child: child),
                    ),
                  ),
                );
              },
              child: character == null ? const SizedBox() : MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () { interaction.forward(from: 0); onChoose(); },
                  child: Image.asset('$avatarRoot${character!.path}',
                    fit: BoxFit.contain, alignment: Alignment.bottomCenter,
                    errorBuilder: (_, __, ___) => const Icon(WayNorthIcons.user, size: 160, color: grey)),
                ),
              ),
            )),
          Positioned(left: 20, right: 20, bottom: 15, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                _Tag(character?.testament ?? 'SCRIPTURE'),
                const SizedBox(width: 7),
                _Tag(character?.age ?? ''),
              ]),
              const SizedBox(height: 9),
              Text(character?.ageLine ?? 'Age details', style: const TextStyle(
                fontSize: 10, color: grey, fontWeight: FontWeight.w600)),
              const SizedBox(height: 9),
              Row(children: [
                Expanded(child: _InfoTile(label: 'STORY', value: character?.name ?? 'Adam',
                  icon: WayNorthIcons.bookOpenText)),
                const SizedBox(width: 9),
                Expanded(child: _InfoTile(label: 'REFERENCE', value: _referenceFor(character),
                  icon: WayNorthIcons.bookOpen)),
              ]),
              const SizedBox(height: 8),
              SizedBox(height: 54, child: CustomPaint(
                painter: MiniLinePainter(animation), child: const SizedBox.expand())),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(
                onPressed: onChoose, icon: const Icon(WayNorthIcons.arrowsLeftRight, size: 15),
                label: const Text('Change character', style: TextStyle(fontSize: 10)),
                style: TextButton.styleFrom(foregroundColor: champagneRoseGold))),
            ])),
        ]),
      ),
    ),
  );

  String _referenceFor(BiblicalCharacter? c) {
    if (c == null) return 'Genesis 1–5';
    const refs = {'Adam':'Genesis 1–5','Eve':'Genesis 2–4','Noah':'Genesis 5–10',
      'Abraham':'Genesis 12–25','Moses':'Exodus–Deuteronomy','David':'1 Samuel 16 – 1 Kings 2',
      'Elijah':'1 Kings 17 – 2 Kings 2','Daniel':'Daniel 1–12','Esther':'Esther 1–10',
      'Ruth':'Ruth 1–4','Paul':'Acts 9–28','Peter':'The Gospels; Acts'};
    return refs[c.name] ?? 'See character study';
  }
}

class _FrostedTile extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const _FrostedTile({required this.child, this.padding = const EdgeInsets.all(9), this.radius = 14});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.58),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withOpacity(.88), width: 1),
          boxShadow: [BoxShadow(color: ink.withOpacity(.035), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: child,
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  final String text; const _Tag(this.text);
  @override
  Widget build(BuildContext context) => _FrostedTile(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), radius: 14,
    child: Text(text.toUpperCase(), style: const TextStyle(fontSize: 8,
      letterSpacing: .55, fontWeight: FontWeight.w700, color: grey)),
  );
}

class _InfoTile extends StatelessWidget {
  final String label, value; final IconData icon;
  const _InfoTile({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => _FrostedTile(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), radius: 15,
    child: Row(children: [
      Icon(icon, size: 16, color: grey), const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 7, letterSpacing: 1,
          fontWeight: FontWeight.w700, color: grey)),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: ink)),
      ])),
    ]),
  );
}

class _StudyPulseCard extends StatelessWidget {
  final AnimationController animation;
  const _StudyPulseCard({required this.animation});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(22)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        const Text('TODAY’S STUDY',style:TextStyle(fontSize:9,
          letterSpacing:1.5,fontWeight:FontWeight.w700,color:grey)),
        const Spacer(),_smallCircle(WayNorthIcons.dotsThree),
      ]),
      const SizedBox(height:10),
      Row(children:[
        _StudyStat(label:'PLAN',value:'Genesis 1–2'),
        const SizedBox(width:26),
        _StudyStat(label:'STATUS',value:'Ready to begin'),
        const Spacer(),
        const Text('01',style:TextStyle(fontSize:43,height:1,
          fontWeight:FontWeight.w700,letterSpacing:-2,color:ink)),
        const Text(' / 02',style:TextStyle(fontSize:10,color:grey)),
      ]),
      const Spacer(),
      Row(children:const [
        Icon(WayNorthIcons.circle,size:6,color:champagneRoseGold),SizedBox(width:5),
        Text('Your reading pathway',style:TextStyle(fontSize:9,color:grey)),
        Spacer(),Text('GENESIS',style:TextStyle(fontSize:8,
          letterSpacing:1,fontWeight:FontWeight.w700,color:grey)),
      ]),
      const SizedBox(height:6),
      Expanded(child:CustomPaint(painter:DottedPulsePainter(animation),
        child:const SizedBox.expand())),
    ]),
  );
}

class _StudyStat extends StatelessWidget {
  final String label,value; const _StudyStat({required this.label,required this.value});
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,
    children:[
      Text(label,style:const TextStyle(fontSize:8,letterSpacing:1,
        fontWeight:FontWeight.w700,color:grey)),
      const SizedBox(height:4),
      Text(value,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:ink)),
    ]);
}

class _LibraryCard extends StatelessWidget {
  final AnimationController animation;
  final AnimationController interaction;
  final VoidCallback onExplore;
  const _LibraryCard({required this.animation, required this.interaction, required this.onExplore});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(25),
    child: Material(
      color: Colors.transparent,
      child: Container(
        key: const ValueKey('creation_glance_gradient_surface'),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8C8B2),
              Color(0xFFD8B394),
              Color(0xFFC6A490),
            ],
            stops: [0, .48, 1],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: lightChampagne.withOpacity(.82), width: 1.15),
          boxShadow: [
            BoxShadow(color: warmBronze.withOpacity(.18), blurRadius: 22, offset: const Offset(0, 7)),
          ],
        ),
        child: LayoutBuilder(builder: (context, box) {
          final compact = box.maxHeight < 180;
          final globeSize = math.min(box.maxHeight * 1.16, box.maxWidth * .76);
          return Stack(clipBehavior: Clip.hardEdge, children: [
            // A soft highlight keeps the accent surface dimensional without
            // returning to the heavy black treatment of the previous card.
            Positioned.fill(
              child: IgnorePointer(child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(.72, -.72),
                    radius: 1.12,
                    colors: [Colors.white.withOpacity(.20), Colors.white.withOpacity(0)],
                  ),
                ),
              )),
            ),
            Positioned(
              right: -globeSize * .075,
              top: (box.maxHeight - globeSize) / 2,
              width: globeSize,
              height: globeSize,
              child: AnimatedBuilder(
                animation: Listenable.merge([animation, interaction]),
                builder: (context, child) {
                  final tap = math.sin(interaction.value * math.pi);
                  final drift = math.sin(animation.value * math.pi * 2);
                  return Transform.translate(
                    offset: Offset(-tap * 5, drift * 1.8 - tap * 5),
                    child: Transform.scale(
                      scale: 1 + tap * .025 + drift * .0025,
                      child: child,
                    ),
                  );
                },
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    key: const ValueKey('creation_globe_interaction'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () { interaction.forward(from: 0); onExplore(); },
                    child: Image.asset(
                      'assets/images/earth_globe_accent_cutout.png',
                      key: const ValueKey('creation_globe_image'),
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),
            // Localized warm shade behind the copy; the right side stays clear
            // so the globe remains the dominant visual on that half of the card.
            Positioned.fill(
              child: IgnorePointer(child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      warmBronze.withOpacity(.30),
                      champagneRoseGold.withOpacity(.22),
                      Colors.transparent,
                    ],
                    stops: const [0, .48, .82],
                  ),
                ),
              )),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(17, compact ? 9 : 14, 16, compact ? 7 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(WayNorthIcons.globe, size: 14, color: white),
                    const SizedBox(width: 7),
                    const Expanded(child: Text('CREATION AT A GLANCE', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 8, letterSpacing: 1.25, fontWeight: FontWeight.w800, color: white))),
                    const SizedBox(width: 5),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onExplore,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.19),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white.withOpacity(.42)),
                          ),
                          child: const Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(WayNorthIcons.compass, size: 11, color: white),
                            SizedBox(width: 5),
                            Text('EXPLORE', style: TextStyle(fontSize: 7, letterSpacing: .75, fontWeight: FontWeight.w800, color: white)),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                  if (compact) const SizedBox(height: 3) else const Spacer(),
                  Text('The world,', style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: compact ? 18 : 22, height: 1, fontWeight: FontWeight.w600, color: white, letterSpacing: -.5)),
                  Text('beautifully made.', style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: compact ? 18 : 22, height: 1.08, fontWeight: FontWeight.w600, color: white, letterSpacing: -.5)),
                  SizedBox(height: compact ? 3 : 6),
                  const SizedBox(width: 220, child: Text('Explore continents, oceans and the remarkable world described throughout Scripture.', maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 8, height: 1.35, color: Color(0xFFFFF8F3)))),
                  SizedBox(height: compact ? 4 : 9),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    _globeTag('7 continents'),
                    const SizedBox(width: 5),
                    _globeTag('5 oceans'),
                  ]),
                ],
              ),
            ),
          ]);
        }),
      ),
    ),
  );

  Widget _globeTag(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.20),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(.40)),
    ),
    child: Text(label, style: const TextStyle(fontSize: 7, color: white, fontWeight: FontWeight.w700)),
  );
}

class _JourneySlide {
  final String asset, eyebrow, title, description;
  const _JourneySlide(this.asset, this.eyebrow, this.title, this.description);
}


class _KjvVerse {
  final String text, reference;
  const _KjvVerse(this.text, this.reference);
}

class _BibleVerseCarousel extends StatefulWidget {
  const _BibleVerseCarousel({super.key});
  @override
  State<_BibleVerseCarousel> createState() => _BibleVerseCarouselState();
}

class _BibleVerseCarouselState extends State<_BibleVerseCarousel> {
  static const List<_KjvVerse> _library = [
    _KjvVerse('The LORD is my shepherd; I shall not want.', 'Psalm 23:1'),
    _KjvVerse('I can do all things through Christ which strengtheneth me.', 'Philippians 4:13'),
    _KjvVerse('Be still, and know that I am God.', 'Psalm 46:10'),
    _KjvVerse('The LORD is my light and my salvation; whom shall I fear?', 'Psalm 27:1'),
    _KjvVerse('Trust in the LORD with all thine heart; and lean not unto thine own understanding.', 'Proverbs 3:5'),
    _KjvVerse('For we walk by faith, not by sight.', '2 Corinthians 5:7'),
    _KjvVerse('The name of the LORD is a strong tower: the righteous runneth into it, and is safe.', 'Proverbs 18:10'),
    _KjvVerse('Fear thou not; for I am with thee: be not dismayed; for I am thy God.', 'Isaiah 41:10'),
    _KjvVerse('The joy of the LORD is your strength.', 'Nehemiah 8:10'),
    _KjvVerse('Commit thy way unto the LORD; trust also in him; and he shall bring it to pass.', 'Psalm 37:5'),
    _KjvVerse('Let all your things be done with charity.', '1 Corinthians 16:14'),
    _KjvVerse('Thy word is a lamp unto my feet, and a light unto my path.', 'Psalm 119:105'),
    _KjvVerse('With God all things are possible.', 'Matthew 19:26'),
    _KjvVerse('Casting all your care upon him; for he careth for you.', '1 Peter 5:7'),
    _KjvVerse('This is the day which the LORD hath made; we will rejoice and be glad in it.', 'Psalm 118:24'),
    _KjvVerse('And let the peace of God rule in your hearts.', 'Colossians 3:15'),
    _KjvVerse('The LORD is good, a strong hold in the day of trouble; and he knoweth them that trust in him.', 'Nahum 1:7'),
    _KjvVerse('But they that wait upon the LORD shall renew their strength; they shall mount up with wings as eagles.', 'Isaiah 40:31'),
    _KjvVerse('In all thy ways acknowledge him, and he shall direct thy paths.', 'Proverbs 3:6'),
    _KjvVerse('Let not your heart be troubled: ye believe in God, believe also in me.', 'John 14:1'),
    _KjvVerse('The LORD shall fight for you, and ye shall hold your peace.', 'Exodus 14:14'),
    _KjvVerse('O give thanks unto the LORD; for he is good: for his mercy endureth for ever.', 'Psalm 107:1'),
    _KjvVerse('Be not overcome of evil, but overcome evil with good.', 'Romans 12:21'),
    _KjvVerse('And above all these things put on charity, which is the bond of perfectness.', 'Colossians 3:14'),
    _KjvVerse('For God hath not given us the spirit of fear; but of power, and of love, and of a sound mind.', '2 Timothy 1:7'),
    _KjvVerse('Delight thyself also in the LORD; and he shall give thee the desires of thine heart.', 'Psalm 37:4'),
  ];
  static const List<List<Color>> _gradients = [
    [Color(0xFF183B3A), Color(0xFF39766A), Color(0xFF91A98A)],
    [Color(0xFF282D52), Color(0xFF665C91), Color(0xFFB19AB8)],
    [Color(0xFF713F35), Color(0xFFB56D50), Color(0xFFE0B58A)],
    [Color(0xFF243E5A), Color(0xFF477C9A), Color(0xFF9ABAC0)],
    [Color(0xFF4B344F), Color(0xFF90617D), Color(0xFFD1A5A5)],
    [Color(0xFF394638), Color(0xFF71865B), Color(0xFFB7B68A)],
  ];

  late final PageController _controller = PageController(viewportFraction:.80);
  late List<_KjvVerse> _verses;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _verses = _makeSelection();
  }

  List<_KjvVerse> _makeSelection() {
    final shuffled = List<_KjvVerse>.of(_library)..shuffle(math.Random());
    return shuffled.take(12).toList();
  }

  void _refresh() {
    setState(() {
      _verses = _makeSelection();
      _index = 0;
    });
    if (_controller.hasClients) {
      _controller.jumpToPage(0);
    }
  }

  void _move(int delta) {
    final target = (_index + delta).clamp(0, _verses.length - 1).toInt();
    if (target != _index) {
      _controller.animateToPage(target,
        duration: const Duration(milliseconds:520),
        curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment:CrossAxisAlignment.start,
    children:[
      Row(children:[
        const Expanded(child:Column(
          crossAxisAlignment:CrossAxisAlignment.start,
          children:[
            Text('A WORD FOR YOUR JOURNEY',style:TextStyle(
              fontSize:9,letterSpacing:1.7,fontWeight:FontWeight.w800,color:grey)),
            SizedBox(height:3),
            Text('Let the Word guide you.',style:TextStyle(
              fontSize:18,fontWeight:FontWeight.w700,color:ink)),
          ])),
        IconButton(
          tooltip:'Discover another selection',
          onPressed:_refresh,
          icon:const Icon(WayNorthIcons.shuffle,color:champagneRoseGold,size:20)),
        IconButton(
          tooltip:'Previous verse',
          onPressed:()=>_move(-1),
          icon:const Icon(WayNorthIcons.arrowLeft,color:ink,size:19)),
        IconButton(
          tooltip:'Next verse',
          onPressed:()=>_move(1),
          icon:const Icon(WayNorthIcons.arrowRight,color:ink,size:19)),
      ]),
      const SizedBox(height:9),
      Expanded(child:PageView.builder(
        controller:_controller,
        itemCount:_verses.length,
        padEnds:false,
        physics:const BouncingScrollPhysics(),
        onPageChanged:(i)=>setState(()=>_index=i),
        itemBuilder:(context,index){
          final verse=_verses[index];
          final colors=_gradients[index % _gradients.length];
          return Padding(
            padding:const EdgeInsets.only(right:12,bottom:3),
            child:ClipRRect(
              borderRadius:BorderRadius.circular(23),
              child:DecoratedBox(
                decoration:BoxDecoration(
                  gradient:LinearGradient(
                    begin:Alignment.topLeft,end:Alignment.bottomRight,
                    colors:colors,
                    stops:const [0,.55,1]),
                  boxShadow:[BoxShadow(
                    color:colors.first.withOpacity(.18),
                    blurRadius:15,offset:const Offset(0,6))]),
                child:Stack(children:[
                  Positioned(right:-20,top:-38,
                    child:Container(width:150,height:150,
                      decoration:BoxDecoration(
                        shape:BoxShape.circle,
                        border:Border.all(color:white.withOpacity(.09),width:22)))),
                  Positioned(right:30,bottom:-65,
                    child:Container(width:170,height:170,
                      decoration:BoxDecoration(
                        shape:BoxShape.circle,
                        border:Border.all(color:white.withOpacity(.07),width:28)))),
                  Padding(
                    padding:const EdgeInsets.fromLTRB(22,14,22,13),
                    child:Column(
                      crossAxisAlignment:CrossAxisAlignment.start,
                      children:[
                        Row(children:[
                          const Icon(WayNorthIcons.bookOpenText,
                            color:Colors.white70,size:15),
                          const SizedBox(width:7),
                          Text('KING JAMES VERSION',
                            style:TextStyle(color:white.withOpacity(.78),
                              fontSize:8,letterSpacing:1.35,fontWeight:FontWeight.w800)),
                          const Spacer(),
                          Text('${index+1}'.padLeft(2,'0'),
                            style:TextStyle(color:white.withOpacity(.55),
                              fontSize:9,fontWeight:FontWeight.w700)),
                        ]),
                        const Spacer(),
                        Text('“${verse.text}”',
                          maxLines:3,overflow:TextOverflow.ellipsis,
                          style:const TextStyle(color:white,fontSize:16,
                            height:1.32,fontWeight:FontWeight.w600,
                            letterSpacing:-.2)),
                        const SizedBox(height:10),
                        Row(children:[
                          Container(width:22,height:2,
                            decoration:BoxDecoration(color:white.withOpacity(.7),
                              borderRadius:BorderRadius.circular(2))),
                          const SizedBox(width:8),
                          Text(verse.reference.toUpperCase(),
                            style:const TextStyle(color:white,fontSize:9,
                              letterSpacing:1.2,fontWeight:FontWeight.w800)),
                        ]),
                      ]),
                  ),
                ]),
              ),
            ),
          );
        },
      )),
      const SizedBox(height:5),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
        ...List.generate(_verses.length,(i){
          final active=i==_index;
          return AnimatedContainer(
            duration:const Duration(milliseconds:220),
            curve:Curves.easeOut,
            margin:const EdgeInsets.symmetric(horizontal:2),
            width:active?17:5,height:5,
            decoration:BoxDecoration(
              color:active?champagneRoseGold:ink.withOpacity(.16),
              borderRadius:BorderRadius.circular(8)),
          );
        }),
      ]),
    ],
  );
}

class _ScriptureSlideshowCard extends StatefulWidget {
  const _ScriptureSlideshowCard({super.key});

  @override
  State<_ScriptureSlideshowCard> createState() => _ScriptureSlideshowCardState();
}

class _ScriptureSlideshowCardState extends State<_ScriptureSlideshowCard> {
  static const List<_JourneySlide> _slides = [
    _JourneySlide('pexels-caleboquendo-13169935.webp', 'WORSHIP & PRAISE',
      'A heart lifted in worship', 'Make room for gratitude, praise and a deeper awareness of God.'),
    _JourneySlide('pexels-caleboquendo-15689008.webp', 'GATHER TOGETHER',
      'Faith grows in community', 'Discover the beauty of worshipping, learning and growing together.'),
    _JourneySlide('pexels-caleboquendo-15689010.webp', 'WORSHIP & PRAISE',
      'Lift your eyes heavenward', 'Let every day become an invitation to draw closer to the Lord.'),
    _JourneySlide('pexels-caleboquendo-34611898.webp', 'A MOMENT OF PRAISE',
      'Bring your whole heart', 'Come as you are, and let praise shape the atmosphere around you.'),
    _JourneySlide('pexels-caleboquendo-34612562.webp', 'WORSHIP & PRAISE',
      'Find strength in His presence', 'Pause, reflect and remember the One who walks beside you.'),
    _JourneySlide('pexels-caleboquendo-39006371.webp', 'PRAYER & DEVOTION',
      'Make space for stillness', 'A quiet moment with God can bring fresh perspective to your day.'),
    _JourneySlide('pexels-chris-liu-753004655-23021427.webp', 'SCRIPTURE & REFLECTION',
      'Let the Word take root', 'Return to Scripture and discover wisdom for the journey ahead.'),
    _JourneySlide('pexels-ivan-s-8955515.webp', 'FAITH IN EVERYDAY LIFE',
      'Keep your eyes on the cross', 'Remember the hope at the centre of the Christian story.'),
    _JourneySlide('pexels-jibarofoto-2258251.webp', 'PRAYER & DEVOTION',
      'A moment to listen', 'Slow down, open the Word and make room for a thoughtful prayer.'),
    _JourneySlide('pexels-juliano-couto-1542707-10916607.webp', 'THE HOPE OF THE CROSS',
      'Love that changes everything', 'Reflect on the sacrifice that gives the Christian faith its hope.'),
    _JourneySlide('pexels-leonardmandala-15485208.webp', 'WALKING WITH GOD',
      'Carry faith into the everyday', 'Small reminders of faith can keep your heart anchored through the day.'),
    _JourneySlide('pexels-olivia-3216244-20221486.webp', 'THE WAY OF FAITH',
      'Choose the path of hope', 'Let the example of Jesus guide the choices you make today.'),
    _JourneySlide('pexels-orbabz-1963304473-34338550.webp', 'TIME IN THE WORD',
      'Return to the living Word', 'Read slowly, reflect honestly and let Scripture speak into your life.'),
    _JourneySlide('pexels-rodolfoclix-1615776.webp', 'PRAYER & TRUST',
      'Be still and trust', 'Bring your questions, hopes and worries to God in prayer.'),
    _JourneySlide('pexels-savya-kapudasi-3245617-16583746.webp', 'A QUIET MOMENT',
      'Let faith steady your steps', 'Find a little quiet to reflect on what matters most.'),
    _JourneySlide('pexels-tara-winstead-8383444.webp', 'PRAYER & DEVOTION',
      'Begin with a simple prayer', 'A sincere prayer is a beautiful place to begin again.'),
    _JourneySlide('pexels-tara-winstead-8383493.webp', 'PRAYER & DEVOTION',
      'Make prayer part of your rhythm', 'Create a daily moment to give thanks, seek wisdom and grow.'),
    _JourneySlide('pexels-tima-miroshnichenko-5206036.webp', 'SCRIPTURE & REFLECTION',
      'Read with an open heart', 'Let each passage invite you to reflect, learn and respond.'),
    _JourneySlide('pexels-vladimirsrajber-18290579.webp', 'THE HOPE OF CHRIST',
      'A light that never fades', 'The hope of Christ remains, even when the road feels uncertain.'),
    _JourneySlide('pexels-yfnphilip-8735581.webp', 'GROW IN THE WORD',
      'Build your life on truth', 'Keep discovering the story, wisdom and promises found in Scripture.'),
  ];

  late final PageController _pageController = PageController();
  Timer? _timer;
  int _index = 0;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _startSlideshow();
  }

  void _startSlideshow() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 6500), (_) {
      if (!mounted || _hovered || !_pageController.hasClients) return;
      final next = (_index + 1) % _slides.length;
      _pageController.animateToPage(next,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic);
    });
  }

  void _goTo(int index) {
    _pageController.animateToPage(index,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    cursor: SystemMouseCursors.click,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(fit: StackFit.expand, children: [
        PageView.builder(
          controller: _pageController,
          itemCount: _slides.length,
          onPageChanged: (value) => setState(() => _index = value),
          itemBuilder: (context, index) {
            final slide = _slides[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _goTo((index + 1) % _slides.length),
              child: Stack(fit: StackFit.expand, children: [
                Image.asset('assets/images/journey_slideshow/${slide.asset}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: const Color(0xFF343A3D))),
                // A restrained warm champagne colour wash blends the photography into
                // WAY/NORTH's palette while keeping the original image recognisable.
                DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight, end: Alignment.bottomLeft,
                    colors: [
                      const Color(0xFF17212A).withOpacity(.12),
                      const Color(0xFF222326).withOpacity(.24),
                      const Color(0xFF171719).withOpacity(.88),
                    ],
                    stops: const [0, .38, 1],
                  ),
                )),
                DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [champagneRoseGold.withOpacity(.22), Colors.transparent,
                      const Color(0xFF17212A).withOpacity(.10)],
                  ),
                )),
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.19),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(.32)),
                        ),
                        child: Text(slide.eyebrow,
                          style: const TextStyle(fontSize: 7, letterSpacing: 1.1,
                            fontWeight: FontWeight.w800, color: white)),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(.22),
                          borderRadius: BorderRadius.circular(20)),
                        child: Text('${(index + 1).toString().padLeft(2, '0')} / ${_slides.length}',
                          style: const TextStyle(fontSize: 8, color: white,
                            fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0, .10), end: Offset.zero)
                            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey(index),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(slide.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 17, height: 1.08,
                              letterSpacing: -.35, fontWeight: FontWeight.w800, color: white)),
                          const SizedBox(height: 6),
                          Text(slide.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 9, height: 1.4,
                              color: white.withOpacity(.88), fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 13),
                    Row(children: [
                      ...List.generate(_slides.length, (dot) {
                        final active = dot == _index;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _goTo(dot),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 5, top: 4, bottom: 4),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: active ? 17 : 5, height: 5,
                              decoration: BoxDecoration(
                                color: active ? champagneRoseGold : white.withOpacity(.62),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        );
                      }),
                      const Spacer(),
                      Icon(WayNorthIcons.arrowRight, size: 14,
                        color: white.withOpacity(.9)),
                    ]),
                  ]),
                ),
              ]),
            );
          },
        ),
        // Soft edge highlight gives the photographic card a refined glass-like finish.
        IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(.40), width: 1),
        ))),
      ]),
    ),
  );
}

class _ResumeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(20),
      border:Border.all(color:Colors.white.withOpacity(.9)),
      boxShadow:[BoxShadow(color:ink.withOpacity(.035),blurRadius:16,offset:const Offset(0,5))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('CONTINUE EXPLORING',style:TextStyle(fontSize:8,
        letterSpacing:1.2,fontWeight:FontWeight.w700,color:grey)),
      const Spacer(),
      const Text('The story of Adam',style:TextStyle(fontSize:15,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:4),
      const Text('Creation · The garden · The fall',style:TextStyle(fontSize:9,color:grey)),
      const Spacer(),
      const Text('Open character study  →',style:TextStyle(fontSize:9,
        color:champagneRoseGold,fontWeight:FontWeight.w700)),
    ]));
}

Widget _companionSmallCircle(IconData icon) => ClipOval(
  child: BackdropFilter.grouped(
    filter: ui.ImageFilter.blur(
      sigmaX: _NorthGlassTokens.microBlur,
      sigmaY: _NorthGlassTokens.microBlur,
    ),
    child: Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(.72),
            Colors.white.withOpacity(.30),
          ],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(.88)),
        boxShadow: [
          BoxShadow(color: ink.withOpacity(.07), blurRadius: 9, offset: const Offset(0, 3)),
        ],
      ),
      child: Icon(icon, size: 13, color: grey),
    ),
  ),
);

Widget _smallCircle(IconData icon) => Container(
  width: 25,
  height: 25,
  decoration: const BoxDecoration(
    color: Color(0xFFF5F5F3),
    shape: BoxShape.circle,
  ),
  child: Icon(icon, size: 13, color: grey),
);

class _NavigationDeck extends StatelessWidget {
  final bool desktop; final int selected; final AnimationController roll;
  final ValueChanged<int> onTap;
  const _NavigationDeck({required this.desktop,required this.selected,
    required this.roll,required this.onTap});
  @override
  Widget build(BuildContext context) {
    final entries=desktop
      ? const [(WayNorthIcons.calendarBlank,'Journey'),
        (WayNorthIcons.bookOpen,'Bible'),(WayNorthIcons.house,'Home'),
        (WayNorthIcons.usersThree,'People'),(WayNorthIcons.user,'Profile')]
      : const [(WayNorthIcons.calendarBlank,'Journey'),
        (WayNorthIcons.house,'Home'),(WayNorthIcons.user,'Profile')];
    if (!desktop) {
      return Container(
        padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
        decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(36),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(.15),blurRadius:24,offset:const Offset(0,9))]),
        child:Row(mainAxisSize:MainAxisSize.min,children:List.generate(entries.length,(i)=>
          _navItem(entries[i].$1,entries[i].$2,i==selected,()=>onTap(i),false))));
    }
    return _CurvedDesktopDock(entries:entries,selected:selected,roll:roll,onTap:onTap);

  }

  Widget _navItem(IconData icon,String label,bool active,VoidCallback tap,bool desktopItem)=>
    GestureDetector(onTap:tap,behavior:HitTestBehavior.opaque,
      child:AnimatedContainer(duration:const Duration(milliseconds:300),curve:Curves.easeOutCubic,
        width:desktopItem?65:54,height:desktopItem?61:50,
        margin:EdgeInsets.symmetric(horizontal:desktopItem?1:3),
        child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
          AnimatedContainer(duration:const Duration(milliseconds:300),curve:Curves.easeOutBack,
            width:active?(desktopItem?43:38):(desktopItem?38:34),
            height:active?(desktopItem?43:38):(desktopItem?38:34),
            decoration:BoxDecoration(color:active?(desktopItem?ink:champagneRoseGold):Colors.transparent,
              shape:BoxShape.circle,
              boxShadow:active&&desktopItem?[BoxShadow(color:ink.withOpacity(.18),blurRadius:12,offset:const Offset(0,4))]:[]),
            child:Icon(active ? WayNorthIcons.selected(icon) : icon,size:active?21:19,color:active?white:const Color(0xFF454545))),
          if(desktopItem) ...[
            const SizedBox(height:2),
            Text(active?label:'',style:const TextStyle(fontSize:7,height:1,
              color:ink,fontWeight:FontWeight.w700)),
          ],
        ])));
}


class _CurvedDesktopDock extends StatelessWidget {
  final List<(IconData,String)> entries;
  final int selected;
  final AnimationController roll;
  final ValueChanged<int> onTap;

  const _CurvedDesktopDock({
    required this.entries,
    required this.selected,
    required this.roll,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: const ValueKey('desktop_navigation_dome'),
    behavior: HitTestBehavior.opaque,
    onHorizontalDragEnd: (details) {
      final velocity = details.primaryVelocity ?? 0;
      if (velocity.abs() > 80) {
        onTap((selected + (velocity < 0 ? 1 : -1)) % entries.length);
      }
    },
    child: AnimatedBuilder(
      animation: roll,
      builder: (context, child) {
        final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        final lift = reducedMotion ? 0.0 : math.sin(roll.value * math.pi) * -3.0;
        return Transform.translate(
          offset: Offset(0, lift),
          child: SizedBox(
            width: 430,
            height: 116,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // The blur now samples the dashboard directly. The old
                // implementation painted an opaque dome before BackdropFilter,
                // which blurred its own shell instead of the moving content.
                Positioned.fill(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(painter: _DockDomeShadowPainter()),
                      ClipPath(
                        key: const ValueKey('desktop_navigation_glass_material'),
                        clipper: _DockDomeClipper(),
                        child: BackdropFilter.grouped(
                          filter: ui.ImageFilter.blur(
                            sigmaX: _NorthGlassTokens.navigationBlur,
                            sigmaY: _NorthGlassTokens.navigationBlur,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withOpacity(.28),
                                  const Color(0xFFF8F7F5).withOpacity(.36),
                                  _NorthGlassTokens.warmRefraction.withOpacity(.30),
                                ],
                                stops: const [0, .46, 1],
                              ),
                            ),
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: CustomPaint(foregroundPainter: _DockDomePainter()),
                      ),
                    ],
                  ),
                ),
                ...List.generate(entries.length, (slot) {
                  const centers = <Offset>[
                    Offset(45, 57),
                    Offset(130, 34),
                    Offset(215, 24),
                    Offset(300, 34),
                    Offset(385, 57),
                  ];
                  final itemIndex = (selected + slot - 2 + entries.length) % entries.length;
                  final active = slot == 2;
                  final diameter = active ? 53.0 : 43.0;
                  final center = centers[slot];
                  return AnimatedPositioned(
                    duration: reducedMotion
                        ? const Duration(milliseconds: 1)
                        : const Duration(milliseconds: 460),
                    curve: Curves.easeOutCubic,
                    left: center.dx - diameter / 2,
                    top: center.dy - diameter / 2,
                    width: diameter,
                    height: diameter,
                    child: _DesktopDockButton(
                      key: ValueKey('desktop_dock_button_$itemIndex'),
                      icon: entries[itemIndex].$1,
                      label: entries[itemIndex].$2,
                      selected: active,
                      onTap: () => onTap(itemIndex),
                    ),
                  );
                }),
                Positioned(
                  left: 150,
                  right: 150,
                  bottom: 8,
                  height: 15,
                  child: IgnorePointer(
                    child: AnimatedSwitcher(
                      duration: reducedMotion
                          ? const Duration(milliseconds: 1)
                          : const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .25),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        entries[selected].$2.toUpperCase(),
                        key: ValueKey('dock_label_$selected'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8,
                          height: 1,
                          letterSpacing: 1.15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF34312F),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _DesktopDockButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DesktopDockButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_DesktopDockButton> createState() => _DesktopDockButtonState();
}

class _DesktopDockButtonState extends State<_DesktopDockButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final diameter = selected ? 53.0 : 43.0;
    return Semantics(
      button: true,
      selected: selected,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: InkWell(
            customBorder: const CircleBorder(),
            canRequestFocus: true,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onFocusChange: (focused) => setState(() => _focused = focused),
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: AnimatedScale(
              scale: _pressed ? .93 : (_hovered ? 1.075 : 1),
              duration: reducedMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: reducedMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 230),
                curve: Curves.easeOutCubic,
                width: diameter,
                height: diameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: selected
                        ? [
                            const Color(0xFF947565).withOpacity(.96),
                            deepTaupe.withOpacity(.88),
                            const Color(0xFF60483E).withOpacity(.92),
                          ]
                        : [
                            Colors.white.withOpacity(_hovered ? .56 : .30),
                            Colors.white.withOpacity(_hovered ? .34 : .14),
                          ],
                  ),
                  border: Border.all(
                    color: selected
                        ? Colors.white.withOpacity(.92)
                        : (_focused
                            ? champagneRoseGold.withOpacity(.92)
                            : Colors.white.withOpacity(_hovered ? .88 : .62)),
                    width: _focused ? 2.0 : (selected ? 1.5 : 1.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF292522).withOpacity(
                        selected ? .25 : (_hovered ? .17 : .105),
                      ),
                      blurRadius: selected ? 19 : (_hovered ? 16 : 11),
                      spreadRadius: selected ? 1 : 0,
                      offset: Offset(0, selected ? 6 : (_hovered ? 5 : 3)),
                    ),
                    if (selected)
                      BoxShadow(
                        color: champagneRoseGold.withOpacity(.13),
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: reducedMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: Icon(
                      widget.selected ? WayNorthIcons.selected(widget.icon) : widget.icon,
                      key: ValueKey('${widget.label}_${widget.selected}'),
                      size: selected ? 22 : 19,
                      color: selected
                          ? Colors.white
                          : const Color(0xFF514D49),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockDomeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 55)
    ..quadraticBezierTo(size.width * .5, 1, size.width, 55)
    ..lineTo(size.width, size.height - 8)
    ..quadraticBezierTo(size.width * .5, size.height + 5, 0, size.height - 8)
    ..close();

  @override
  bool shouldReclip(covariant _DockDomeClipper oldClipper) => false;
}

class _DockDomeShadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = _DockDomeClipper().getClip(size);
    canvas.drawShadow(
      path,
      ink.withOpacity(_NorthGlassTokens.navigationShadowOpacity),
      23,
      true,
    );
  }

  @override
  bool shouldRepaint(covariant _DockDomeShadowPainter oldDelegate) => false;
}

class _DockDomePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = _DockDomeClipper().getClip(size);

    // Fine outer rim and a moving-light impression from a fixed, soft
    // specular gradient. The painter is foreground-only; it never blocks blur.
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.topRight,
        colors: [
          Color(0x70FFFFFF),
          _NorthGlassTokens.coolHighlight,
          _NorthGlassTokens.rimHighlight,
          Color(0x55FFFFFF),
        ],
        stops: [0, .30, .68, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, edge);

    final topGlint = Path()
      ..moveTo(2, 55)
      ..quadraticBezierTo(size.width * .5, 0, size.width - 2, 55);
    canvas.drawPath(
      topGlint,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.45
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [
            Color(0x00FFFFFF),
            _NorthGlassTokens.coolHighlight,
            _NorthGlassTokens.softHighlight,
            Color(0x00FFFFFF),
          ],
        ).createShader(Offset.zero & size),
    );

    final lowerRim = Path()
      ..moveTo(3, size.height - 18)
      ..quadraticBezierTo(size.width * .5, size.height + 1, size.width - 3, size.height - 18);
    canvas.drawPath(
      lowerRim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF76685E).withOpacity(.18),
    );
  }

  @override
  bool shouldRepaint(covariant _DockDomePainter oldDelegate) => false;
}

class MiniBarPainter extends CustomPainter {
  final List<double> values; MiniBarPainter({required this.values});
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=champagneRoseGold.withOpacity(.85)..strokeCap=StrokeCap.round..strokeWidth=5;
    final step=size.width/(values.length+1);
    for(var i=0;i<values.length;i++){
      final x=step*(i+1), h=values[i]*size.height;
      canvas.drawLine(Offset(x,size.height),Offset(x,size.height-h),p);
      canvas.drawCircle(Offset(x,size.height-h),2.8,p);
    }
  }
  @override bool shouldRepaint(covariant MiniBarPainter old)=>false;
}

class MiniLinePainter extends CustomPainter {
  final Animation<double> animation;
  MiniLinePainter(this.animation):super(repaint:animation);
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=champagneRoseGold.withOpacity(.82)..style=PaintingStyle.stroke
      ..strokeWidth=2.2..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final path=Path();
    const vals=[.58,.56,.6,.54,.62,.34,.72,.82,.58,.62,.49,.55,.53,.59,.57,.45,.65,.27,.9,.72,.57,.6,.54];
    final phase=animation.value*math.pi*2;
    for(var i=0;i<vals.length;i++){
      final x=i/(vals.length-1)*size.width;
      final drift=math.sin(phase+i*.62)*.035;
      final y=size.height*(1-(vals[i]+drift).clamp(.12,.94).toDouble());
      if(i==0)path.moveTo(x,y);else path.lineTo(x,y);
    }
    canvas.drawPath(path,p);
  }
  @override bool shouldRepaint(covariant MiniLinePainter old)=>old.animation!=animation;
}

class DottedPulsePainter extends CustomPainter {
  final Animation<double> animation;
  DottedPulsePainter(this.animation):super(repaint:animation);
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=champagneRoseGold.withOpacity(.78)..style=PaintingStyle.fill;
    const n=112;
    final phase=animation.value*math.pi*2;
    for(var i=0;i<n;i++){
      final x=i/(n-1)*size.width;
      final base=(math.sin(i*.31+phase*.22)*.22+
        math.sin(i*.105- phase*.35)*.20+math.cos(i*.71+phase*.18)*.09).abs();
      final height=.17+base;
      for(var j=0;j<6;j++){
        final level=(j+1)/7;
        if(level<height){
          final y=size.height-(j+1)*(size.height/7);
          final radius=(j==0?1.65:1.35);
          canvas.drawCircle(Offset(x,y),radius,p);
        }
      }
    }
  }
  @override bool shouldRepaint(covariant DottedPulsePainter old)=>old.animation!=animation;
}



const List<(String,int)> _bibleBooks = [
('Genesis',50),('Exodus',40),('Leviticus',27),('Numbers',36),('Deuteronomy',34),('Joshua',24),('Judges',21),('Ruth',4),('1 Samuel',31),('2 Samuel',24),('1 Kings',22),('2 Kings',25),('1 Chronicles',29),('2 Chronicles',36),('Ezra',10),('Nehemiah',13),('Esther',10),('Job',42),('Psalms',150),('Proverbs',31),('Ecclesiastes',12),('Song of Solomon',8),('Isaiah',66),('Jeremiah',52),('Lamentations',5),('Ezekiel',48),('Daniel',12),('Hosea',14),('Joel',3),('Amos',9),('Obadiah',1),('Jonah',4),('Micah',7),('Nahum',3),('Habakkuk',3),('Zephaniah',3),('Haggai',2),('Zechariah',14),('Malachi',4),('Matthew',28),('Mark',16),('Luke',24),('John',21),('Acts',28),('Romans',16),('1 Corinthians',16),('2 Corinthians',13),('Galatians',6),('Ephesians',6),('Philippians',4),('Colossians',4),('1 Thessalonians',5),('2 Thessalonians',3),('1 Timothy',6),('2 Timothy',4),('Titus',3),('Philemon',1),('Hebrews',13),('James',5),('1 Peter',5),('2 Peter',3),('1 John',5),('2 John',1),('3 John',1),('Jude',1),('Revelation',22),
];

class _WayNorthWorkspacePage extends StatefulWidget {
  final String title, currentPassage;
  final List<BiblicalCharacter> characters;
  final List<String> savedPassages, recentPassages;
  final int readingSeconds;
  final double readingProgress;
  final ValueChanged<String> onOpenPassage, onToggleBookmark;
  final VoidCallback onChooseCharacter, onSearch;
  final ValueChanged<String> onSelectCharacter;
  const _WayNorthWorkspacePage({required this.title,required this.characters,
    required this.savedPassages,required this.recentPassages,required this.currentPassage,
    required this.readingSeconds,required this.readingProgress,required this.onOpenPassage,
    required this.onToggleBookmark,required this.onChooseCharacter,required this.onSelectCharacter,required this.onSearch});
  @override State<_WayNorthWorkspacePage> createState()=>_WayNorthWorkspacePageState();
}
class _WayNorthWorkspacePageState extends State<_WayNorthWorkspacePage> {
  String _book='Genesis';
  int _chapter=1;
  String _filter='';
  @override Widget build(BuildContext context) {
    final title=widget.title;
    return Dialog(backgroundColor:Colors.transparent,insetPadding:const EdgeInsets.all(26),
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1080,maxHeight:760),
        child:Container(decoration:BoxDecoration(color:const Color(0xFFF7F7F4),borderRadius:BorderRadius.circular(28),border:Border.all(color:white,width:1.2),boxShadow:[BoxShadow(color:ink.withOpacity(.22),blurRadius:50,offset:const Offset(0,20))]),
          child:Column(children:[
            Padding(padding:const EdgeInsets.fromLTRB(26,20,20,16),child:Row(children:[
              Container(width:42,height:42,decoration:BoxDecoration(color:ink,borderRadius:BorderRadius.circular(14)),child:const Icon(WayNorthIcons.compass,color:white,size:20)),
              const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('WAY/NORTH WORKSPACE',style:TextStyle(fontFamily:'Oswald',fontSize:9,letterSpacing:1.8,color:grey)),Text(title,style:const TextStyle(fontFamily:'SpaceGrotesk',fontSize:23,fontWeight:FontWeight.w700,color:ink))])),
              IconButton(tooltip:'Search Scripture',onPressed:widget.onSearch,icon:const Icon(WayNorthIcons.magnifyingGlass,color:ink)),IconButton(tooltip:'Close workspace',onPressed:()=>Navigator.pop(context),icon:const Icon(WayNorthIcons.x,color:grey)),
            ])),
            const Divider(height:1,color:Color(0xFFEAE8E3)),
            Expanded(child: MediaQuery.sizeOf(context).width >= 850
                ? WayNorthDesktopTransitions.workspaceContent(
                    keyValue: title,
                    child: _body(title),
                    reducedMotion: MediaQuery.maybeOf(context)?.disableAnimations ?? false,
                  )
                : _body(title)),
          ]),
        ),
      ),
    );
  }
  Widget _body(String title) {
    if(title=='Bible') return _bible();
    if(title=='Journey'||title=='Reading rhythm'||title=='Reading Insights') return _journey();
    if(title=='People'||title=='Character Connections'||title=='Your companion') return _people(title);
    if(title=='Profile') return _profile();
    if(title=='Saved passages') return _saved();
    if(title=='Biblical Timeline') return _timeline();
    if(title=='Scripture Explorer') return _explorer();
    if(title=='Daily Scripture') return _daily();
    if(title=='Appearance & ambience') return _ambience();
    if(title.startsWith('Reading · ')) return _reader(title.substring(10));
    if(title=='Continue Reading') return _reader(widget.currentPassage);
    return _quickActions();
  }
  Widget _bible() {
    final visibleBooks = _bibleBooks.where((b) => b.$1.toLowerCase().contains(_filter)).toList();
    final chapterCount = _bibleBooks.firstWhere((b) => b.$1 == _book).$2;
    final testament = _bibleBooks.indexWhere((b) => b.$1 == _book) < 39 ? 'Old Testament' : 'New Testament';
    return Row(children: [
      SizedBox(width: 320, child: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: TextField(
          onChanged: (v) => setState(() => _filter = v.toLowerCase()),
          decoration: InputDecoration(prefixIcon: const Icon(WayNorthIcons.magnifyingGlass), hintText: 'Find a book', filled: true, fillColor: white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)))),
        Expanded(child: ListView.builder(itemCount: visibleBooks.length, itemBuilder: (c, i) {
          final book = visibleBooks[i];
          final active = book.$1 == _book;
          return ListTile(dense: true, selected: active, selectedTileColor: champagneRoseGoldTint,
            title: Text(book.$1, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: ink)),
            subtitle: Text('${book.$2} chapters', style: const TextStyle(fontSize: 9, color: grey)),
            trailing: active ? const Icon(WayNorthIcons.caretRight, color: champagneRoseGold) : null,
            onTap: () => setState(() { _book = book.$1; _chapter = 1; }));
        })),
      ])),
      const VerticalDivider(width: 1),
      Expanded(child: Padding(padding: const EdgeInsets.all(26), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_book.toUpperCase(), style: const TextStyle(fontFamily: 'Oswald', fontSize: 10, letterSpacing: 2, color: grey)),
        const SizedBox(height: 7),
        Text(_book, style: const TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 34, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 5),
        Text('$chapterCount chapters · $testament', style: const TextStyle(fontSize: 11, color: grey)),
        const SizedBox(height: 22),
        const Text('CHOOSE A CHAPTER', style: TextStyle(fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w800, color: grey)),
        const SizedBox(height: 12),
        Expanded(child: SingleChildScrollView(child: Wrap(spacing: 9, runSpacing: 9, children: List.generate(chapterCount, (i) {
          final chapter = i + 1;
          final active = _chapter == chapter;
          return InkWell(onTap: () {
            setState(() => _chapter = chapter);
            Navigator.pop(context);
            widget.onOpenPassage('$_book $chapter');
          }, borderRadius: BorderRadius.circular(12), child: Container(width: 48, height: 48, alignment: Alignment.center,
            decoration: BoxDecoration(color: active ? ink : white, borderRadius: BorderRadius.circular(12), border: Border.all(color: active ? ink : const Color(0xFFE8E6E1))),
            child: Text('$chapter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: active ? white : ink))));
        })))),
        const Text('Chapter selection is available. Full chapter text is not bundled in this build.', style: TextStyle(fontSize: 10, color: grey)),
      ]))),
    ]);
  }
  Widget _journey()=>SingleChildScrollView(padding:const EdgeInsets.all(26),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('YOUR READING JOURNEY'),const SizedBox(height:8),const Text('Small steps. A lasting rhythm.',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:30,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:20),Row(children:[_stat('TODAY’S TIME','${widget.readingSeconds~/60} min',WayNorthIcons.timer),_stat('READING GOAL','20 minutes',WayNorthIcons.flag),_stat('CURRENT PASSAGE',widget.currentPassage,WayNorthIcons.bookOpen)]),const SizedBox(height:22),_panel('Daily objective','${(widget.readingProgress*100).round()}% of today’s reading objective',LinearProgressIndicator(value:widget.readingProgress,minHeight:8,backgroundColor:champagneRoseGoldTint,valueColor:const AlwaysStoppedAnimation(champagneRoseGold))),const SizedBox(height:16),_panel('Continue where you left off',widget.currentPassage,Align(alignment:Alignment.centerLeft,child:FilledButton.icon(onPressed:()=>widget.onOpenPassage(widget.currentPassage),icon:const Icon(WayNorthIcons.play),label:const Text('Continue reading')))),const SizedBox(height:16),_panel('Reading streak','Your streak begins as you build consecutive days of reading. This device session currently tracks time, not historical day streaks.',const Icon(WayNorthIcons.fire,color:champagneRoseGold,size:28)),const SizedBox(height:8),const Text('RECENT PASSAGES',style:TextStyle(fontSize:9,letterSpacing:1.3,fontWeight:FontWeight.w800,color:grey)),const SizedBox(height:7),...widget.recentPassages.map((reference)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:const Icon(WayNorthIcons.clockCounterClockwise,color:champagneRoseGold,size:17),title:Text(reference,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:ink)),trailing:const Icon(WayNorthIcons.arrowUpRight,size:13,color:grey),onTap:()=>widget.onOpenPassage(reference)))]));
  Widget _people(String title)=>Padding(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow(title.toUpperCase()),const SizedBox(height:7),const Text('Lives woven through Scripture',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:29,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:6),const Text('Browse the supplied character portrait catalogue. Select a portrait to make that person your companion.',style:TextStyle(fontSize:11,color:grey)),const SizedBox(height:14),Expanded(child:GridView.builder(itemCount:widget.characters.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:5,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:.82),itemBuilder:(c,i){final person=widget.characters[i];return InkWell(onTap:()=>widget.onSelectCharacter(person.name),borderRadius:BorderRadius.circular(16),child:Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFECEAE6))),child:Column(children:[Expanded(child:Image.asset('$avatarRoot${person.path}',fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(WayNorthIcons.user,size:42))),Text(person.name,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:ink)),Text(person.role,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:8,color:grey))])));} ))]));
  Widget _profile()=>SingleChildScrollView(padding:const EdgeInsets.all(28),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('YOUR PERSONAL SPACE'),const SizedBox(height:8),const Text('Your WAY/NORTH profile',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:30,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:20),Row(children:[_stat('COMPANION','${widget.characters.length} available',WayNorthIcons.usersThree),_stat('BOOKMARKS','${widget.savedPassages.length}',WayNorthIcons.bookmarkSimple),_stat('RECENT PASSAGES','${widget.recentPassages.length}',WayNorthIcons.clockCounterClockwise)]),const SizedBox(height:20),_panel('Your current study',widget.currentPassage,const SizedBox.shrink()),_panel('Workspace preferences','Desktop-first layout · Warm light surfaces · Champagne Rose Gold accent · Reduced visual noise',const Icon(WayNorthIcons.slidersHorizontal,color:champagneRoseGold))]));
  Widget _saved()=>Padding(padding:const EdgeInsets.all(25),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('YOUR COLLECTION'),const SizedBox(height:8),const Text('Saved passages',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:30,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:15),Expanded(child:widget.savedPassages.isEmpty?const Center(child:Text('Your saved passages will appear here.',style:TextStyle(color:grey))):ListView(children:widget.savedPassages.map((r)=>ListTile(leading:const Icon(WayNorthIcons.bookmarkSimpleFill,color:champagneRoseGold),title:Text(r,style:const TextStyle(fontWeight:FontWeight.w800,color:ink)),trailing:IconButton(onPressed:()=>widget.onToggleBookmark(r),icon:const Icon(WayNorthIcons.bookmarkSimple)),onTap:()=>widget.onOpenPassage(r))).toList()))]));
  Widget _timeline()=>SingleChildScrollView(padding:const EdgeInsets.all(26),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('THE BIBLICAL STORY'),const SizedBox(height:8),const Text('A timeline through Scripture',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:30,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:18),...['Creation · Genesis 1–2','The patriarchs · Genesis 12–50','The Exodus · Exodus 1–15','The kingdom · 1 Samuel–2 Chronicles','Exile and return · Ezra–Nehemiah','The life of Jesus · The four Gospels','The early church · Acts','Letters to the churches · Romans–Jude','The vision of Revelation · Revelation 1–22'].asMap().entries.map((e)=>ListTile(leading:CircleAvatar(backgroundColor:champagneRoseGoldTint,child:Text('${e.key+1}',style:const TextStyle(color:champagneRoseGold,fontWeight:FontWeight.w800))),title:Text(e.value,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:ink)),subtitle:const Text('Explore the related book and chapter in the Bible library.',style:TextStyle(fontSize:9,color:grey)),onTap:()=>widget.onOpenPassage(e.value.split(' · ').last.split('–').first)))]));
  Widget _explorer()=>SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('SCRIPTURE GEOGRAPHY'),const SizedBox(height:8),const Text('Places, journeys & lands',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:30,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:15),ClipRRect(borderRadius:BorderRadius.circular(20),child:Image.asset('assets/images/earth_globe_reference.png',height:280,width:double.infinity,fit:BoxFit.contain)),const SizedBox(height:12),Wrap(spacing:10,runSpacing:10,children:[_place('Jerusalem','A central city in the biblical narrative','2 Samuel 5:6–10',()=>widget.onOpenPassage('2 Samuel 5')), _place('Bethlehem','The birthplace of Jesus','Luke 2:4–7',()=>widget.onOpenPassage('Luke 2')), _place('Nazareth','The town associated with Jesus’ upbringing','Luke 2:39–40',()=>widget.onOpenPassage('Luke 2')), _place('The Sea of Galilee','A setting for many events in Jesus’ ministry','Mark 4:35–41',()=>widget.onOpenPassage('Mark 4')), _place('Mount Sinai','Associated with the giving of the Law','Exodus 19',()=>widget.onOpenPassage('Exodus 19')), _place('The Jordan River','A significant river in biblical journeys','Joshua 3',()=>widget.onOpenPassage('Joshua 3'))]) ]));
  Widget _daily()=>Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[Container(width:64,height:64,decoration:BoxDecoration(color:champagneRoseGoldTint,borderRadius:BorderRadius.circular(22)),child:const Icon(WayNorthIcons.bookOpenText,color:champagneRoseGold,size:28)),const SizedBox(height:18),const Text('Your week in Scripture',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:28,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:8),const Text('Seven daily editions, thoughtfully composed and unlocked as each day arrives.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,height:1.5,color:grey)),const SizedBox(height:20),FilledButton.icon(onPressed:(){final navigator=Navigator.of(context,rootNavigator:true);navigator.pop();navigator.push(WayNorthDesktopTransitions.page<void>(
              (_)=>const DailyScriptureStatusScreen(),
              settingsName:'/daily-scripture',
              reducedMotion: MediaQuery.maybeOf(context)?.disableAnimations ?? false,
            ));},icon:const Icon(WayNorthIcons.arrowsOut),label:const Text('Open Scripture status'),style:FilledButton.styleFrom(backgroundColor:ink,foregroundColor:white,padding:const EdgeInsets.symmetric(horizontal:20,vertical:15)))])));
  Widget _ambience()=>Padding(padding:const EdgeInsets.all(28),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('MAKE THE SPACE YOURS'),const SizedBox(height:8),const Text('A calmer desktop workspace',style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:30,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:18),_panel('Visual character','Warm ivory surfaces, deep ink contrast, Champagne Rose Gold accents, layered glass and a quiet editorial typography system.',const Icon(WayNorthIcons.palette,color:champagneRoseGold)),_panel('Motion','Ambient dot-wave movement and gentle transitions are active on the home dashboard.',const Icon(WayNorthIcons.filmStrip,color:champagneRoseGold))]));
  Widget _reader(String reference)=>Padding(padding:const EdgeInsets.all(28),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_eyebrow('READING SPACE'),const SizedBox(height:8),Text(reference,style:const TextStyle(fontFamily:'PlayfairDisplay',fontSize:32,fontWeight:FontWeight.w700,color:ink)),const SizedBox(height:18),const Text('The selected book and chapter are ready in your reading journey. Full chapter verse text is not included in this project package yet; this view does not invent or fabricate Scripture.',style:TextStyle(fontSize:13,height:1.6,color:grey)),const SizedBox(height:18),Wrap(spacing:10,children:[FilledButton.icon(onPressed:()=>widget.onToggleBookmark(reference),icon:const Icon(WayNorthIcons.bookmarkSimple),label:const Text('Save reference')),OutlinedButton.icon(onPressed:widget.onSearch,icon:const Icon(WayNorthIcons.magnifyingGlass),label:const Text('Find a passage'))]) ]));
  Widget _quickActions()=>Padding(padding:const EdgeInsets.all(28),child:Wrap(spacing:12,runSpacing:12,children:[_action('Search Scripture',WayNorthIcons.magnifyingGlass,widget.onSearch),_action('Open Bible',WayNorthIcons.bookOpen,()=>setState(()=>_book='Genesis')),_action('Your companion',WayNorthIcons.users,widget.onChooseCharacter),_action('Daily Scripture',WayNorthIcons.bookOpenText,()=>Navigator.pop(context))]));
  Widget _stat(String label,String value,IconData icon)=>Expanded(child:Container(margin:const EdgeInsets.only(right:10),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(17)),child:Row(children:[Icon(icon,color:champagneRoseGold,size:18),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:8,letterSpacing:.8,color:grey,fontWeight:FontWeight.w800)),const SizedBox(height:5),Text(value,style:const TextStyle(fontSize:12,color:ink,fontWeight:FontWeight.w800),maxLines:1,overflow:TextOverflow.ellipsis)]))])));
  Widget _panel(String title,String body,Widget trailing)=>Container(width:double.infinity,margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFECEAE6))),child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:ink)),const SizedBox(height:5),Text(body,style:const TextStyle(fontSize:10,height:1.45,color:grey))])),const SizedBox(width:14),trailing]));
  Widget _eyebrow(String s)=>Text(s,style:const TextStyle(fontFamily:'Oswald',fontSize:9,letterSpacing:1.7,fontWeight:FontWeight.w700,color:grey));
  Widget _place(String name,String description,String reference,VoidCallback onTap)=>Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Container(width:300,padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(15)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:ink)),const SizedBox(height:4),Text(description,style:const TextStyle(fontSize:10,color:grey)),const SizedBox(height:7),Row(children:[Text(reference,style:const TextStyle(fontSize:9,color:champagneRoseGold,fontWeight:FontWeight.w800)),const Spacer(),const Icon(WayNorthIcons.arrowUpRight,size:12,color:grey)])]))));
  Widget _action(String label,IconData icon,VoidCallback onTap)=>ActionChip(avatar:Icon(icon,color:champagneRoseGold,size:16),label:Text(label),onPressed:onTap,backgroundColor:white);
}
