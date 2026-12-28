import 'package:flutter/material.dart';
import '../core/waynorth_icons.dart';

import 'daily_scripture_engine.dart';
import 'daily_scripture_photography_engine.dart';
import 'daily_scripture_composition_engine.dart';
import 'daily_scripture_status_screen.dart';
import 'scripture_editorial_artwork.dart';
import '../core/motion/waynorth_desktop_transitions.dart';

/// Desktop dashboard finale for Daily Scripture Editions. It deliberately
/// lives outside the existing dashboard cards so the established composition
/// remains untouched and this feature is the final home-screen element.
class DailyScriptureHero extends StatefulWidget {
  const DailyScriptureHero({super.key});

  @override
  State<DailyScriptureHero> createState() => _DailyScriptureHeroState();
}

class _DailyScriptureHeroState extends State<DailyScriptureHero> {
  final DailyScriptureEngine _scriptures = DailyScriptureEngine();
  final DailyScripturePhotographyEngine _photography =
      DailyScripturePhotographyEngine();
  final DailyScriptureCompositionEngine _compositions =
      DailyScriptureCompositionEngine();

  DailyScriptureEntry? _entry;
  ScripturePhoto? _photo;
  ScriptureCompositionPlan? _plan;
  bool _loading = true;
  bool _hovered = false;
  String? _error;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _loadEdition();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A desktop window can be resized. Re-plan typography for the new card
    // bounds while retaining the persisted verse/photo/composition identity.
    if (_entry != null && _photo != null) _reflow();
  }

  Future<void> _loadEdition() async {
    try {
      await Future.wait([
        _scriptures.initialize(),
        _photography.initialize(),
        _compositions.initialize(),
      ]);
      final week = _scriptures.current;
      if (week == null) throw StateError('No current Scripture week.');
      final today = week.today ?? week.entries[week.currentIndex];
      final photo = await _photography.photoFor(
        day: today.day,
        verseId: today.verse.id,
        preferredOrientation: 'portrait',
        textLength: today.verse.text.length,
        preferredMoods: {today.verse.theme, 'reflective', 'peaceful'},
      );
      if (!mounted) return;
      setState(() {
        _entry = today;
        _photo = photo;
        _loading = false;
      });
      await _compose(today, photo);
      if (mounted) await precacheImage(AssetImage(photo.asset), context);
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _error = 'Today’s Scripture edition is temporarily unavailable.';
      });
    }
  }

  Future<void> _reflow() async {
    final entry = _entry;
    final photo = _photo;
    if (entry != null && photo != null) await _compose(entry, photo);
  }

  Future<void> _compose(DailyScriptureEntry entry, ScripturePhoto photo) async {
    final token = ++_generation;
    final width = MediaQuery.of(context).size.width;
    final plan = await _compositions.compose(ScriptureCompositionRequest(
      day: entry.day,
      verseId: entry.verse.id,
      text: entry.verse.text,
      photo: photo,
      availableWidth: width.clamp(850, 1800).toDouble() - 88,
      availableHeight: 278,
      reducedMotion: MediaQuery.of(context).disableAnimations,
    ));
    if (!mounted || token != _generation) return;
    setState(() => _plan = plan);
  }

  void _openStatus() {
    Navigator.of(context).push(WayNorthDesktopTransitions.page<void>(
      (_) => const DailyScriptureStatusScreen(),
      settingsName: '/daily-scripture',
      reducedMotion: MediaQuery.of(context).disableAnimations,
    ));
  }

  String _dateLabel(String key) {
    final date = DateTime.tryParse(key);
    if (date == null) return 'TODAY’S EDITION';
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    const days = ['SUNDAY', 'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY'];
    return '${days[date.weekday % 7]}  ·  ${date.day} ${months[date.month - 1]} ${date.year}  ·  DAY ${(date.weekday % 7) + 1} OF 7';
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    final photo = _photo;
    final plan = _plan;
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 980;
      final height = compact ? 300.0 : 282.0;
      return Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('A MOMENT IN THE WORD', style: TextStyle(
                fontFamily: 'Oswald', fontSize: 10, letterSpacing: 2.2,
                fontWeight: FontWeight.w800, color: Color(0xFF858585))),
              SizedBox(height: 5),
              Text('Verse of the Day', style: TextStyle(
                fontFamily: 'PlayfairDisplay', fontSize: 27,
                height: 1.05, fontWeight: FontWeight.w700,
                color: Color(0xFF151515), letterSpacing: -.45)),
            ])),
            if (entry != null) Text(_dateLabel(entry.day), style: const TextStyle(
              fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w800,
              color: Color(0xFF858585))),
          ]),
          const SizedBox(height: 7),
          Row(children: [
            const WayNorthIcon(WayNorthIcons.lockKey, size: 12, color: Color(0xFF858585), semanticLabel: 'Daily edition availability'),
            const SizedBox(width: 7),
            const Expanded(child: Text('One new edition each day · Future days open as the week unfolds.',
              style: TextStyle(fontSize: 10, color: Color(0xFF858585), height: 1.4))),
            if (entry != null && _plan != null)
              Text(_plan!.composition.name.toUpperCase(), style: const TextStyle(
                fontSize: 8, letterSpacing: 1.2, fontWeight: FontWeight.w800,
                color: Color(0xFFB16B5D))),
          ]),
          const SizedBox(height: 12),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              offset: _hovered ? const Offset(0, -.012) : Offset.zero,
              child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: height,
              decoration: BoxDecoration(
                color: const Color(0xFF222321),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(_hovered ? .16 : .09),
                  blurRadius: _hovered ? 34 : 24,
                  offset: Offset(0, _hovered ? 15 : 10),
                )],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _openStatus,
                    splashColor: Colors.white.withOpacity(.08),
                    highlightColor: Colors.white.withOpacity(.035),
                    child: Stack(fit: StackFit.expand, children: [
                      if (entry != null && photo != null && plan != null)
                        ScriptureEditorialArtwork(
                          key: ValueKey('${entry.day}-${entry.verse.id}-${plan.composition.id}'),
                          imageAsset: photo.asset,
                          scripture: entry.verse.text,
                          reference: '${entry.verse.reference}  ·  ${entry.verse.translation}',
                          plan: plan,
                          imageAlignment: Alignment(photo.focalX * 2 - 1, photo.focalY * 2 - 1),
                        )
                      else
                        _loadingSurface(),
                      Positioned(
                        right: 22, bottom: 17,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const WayNorthDuotoneIcon(WayNorthIcons.bookOpenTextDuotone, size: 13, color: Colors.white70, secondaryOpacity: .22, semanticLabel: 'Scripture edition'),
                          const SizedBox(width: 7),
                          Text('OPEN THIS WEEK’S SCRIPTURE', style: TextStyle(
                            color: Colors.white.withOpacity(.86), fontSize: 9,
                            letterSpacing: 1.35, fontWeight: FontWeight.w800)),
                          const SizedBox(width: 7),
                          const WayNorthIcon(WayNorthIcons.arrowUpRight, size: 13, color: Colors.white70, semanticLabel: 'Open edition'),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
              ),
            ),
          ),
        ]),
      );
    });
  }

  Widget _loadingSurface() => Container(
    decoration: const BoxDecoration(gradient: LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF3A3935), Color(0xFF171917)])),
    child: Center(child: _error != null
      ? Text(_error!, style: const TextStyle(color: Colors.white70, fontSize: 12))
      : const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(
          strokeWidth: 2, color: Color(0xFFC6A490)))),
  );
}
