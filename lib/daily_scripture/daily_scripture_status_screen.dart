import 'package:flutter/material.dart';
import '../core/waynorth_icons.dart';
import 'package:flutter/services.dart';

import '../core/motion/waynorth_desktop_transitions.dart';

import 'daily_scripture_engine.dart';
import 'daily_scripture_photography_engine.dart';
import 'daily_scripture_composition_engine.dart';
import 'scripture_editorial_artwork.dart';

/// Full-screen weekly Scripture status. Future entries remain inaccessible;
/// previous/current entries and archived weeks can be revisited.
class DailyScriptureStatusScreen extends StatefulWidget {
  const DailyScriptureStatusScreen({super.key});

  @override
  State<DailyScriptureStatusScreen> createState() => _DailyScriptureStatusScreenState();
}

class _DailyScriptureStatusScreenState extends State<DailyScriptureStatusScreen>
    with TickerProviderStateMixin {
  final DailyScriptureEngine _scriptures = DailyScriptureEngine();
  final DailyScripturePhotographyEngine _photography =
      DailyScripturePhotographyEngine();
  final DailyScriptureCompositionEngine _compositions =
      DailyScriptureCompositionEngine();
  late final AnimationController _ambient = AnimationController(
    vsync: this, duration: const Duration(seconds: 26),
  );
  late final AnimationController _entrance = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 820),
  );
  bool _ambientRunning = false;

  WeeklyScriptureCollection? _week;
  bool _isArchive = false;
  bool _loading = true;
  String? _error;
  int _index = 0;
  ScripturePhoto? _photo;
  ScriptureCompositionPlan? _plan;
  DailyScriptureEntry? _renderEntry;
  int _requestToken = 0;

  static const _days = ['SUNDAY', 'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY'];

  @override
  void initState() {
    super.initState();
    _entrance.forward();
    _initialize();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Keep the ambient image movement low-amplitude and stop its ticker when
    // the system requests reduced motion. The desktop entrance is separate.
    final shouldRun = !MediaQuery.of(context).disableAnimations;
    if (shouldRun && !_ambientRunning) {
      _ambientRunning = true;
      _ambient.repeat(reverse: true);
    } else if (!shouldRun && _ambientRunning) {
      _ambientRunning = false;
      _ambient.stop();
      _ambient.value = 0;
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    _entrance.dispose();
    super.dispose();
  }

  bool get _isDesktop => MediaQuery.sizeOf(context).width >= 850;

  Widget _desktopReveal(
    Widget child, {
    required double start,
    required double end,
    Offset from = const Offset(0, .018),
  }) {
    if (!_isDesktop || MediaQuery.of(context).disableAnimations) return child;
    final animation = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: from, end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }

  Future<void> _initialize() async {
    try {
      await Future.wait([
        _scriptures.initialize(),
        _photography.initialize(),
        _compositions.initialize(),
      ]);
      final week = _scriptures.current;
      if (week == null) throw StateError('The weekly Scripture collection is unavailable.');
      if (!mounted) return;
      setState(() {
        _week = week;
        _index = week.currentIndex;
        _loading = false;
      });
      if (_isDesktop && !MediaQuery.of(context).disableAnimations) {
        _entrance.forward(from: 0);
      }
      await _prepareArtwork();
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'The Scripture experience could not be prepared.'; });
    }
  }

  Future<void> _prepareArtwork() async {
    final week = _week;
    if (week == null || _index < 0 || _index >= week.entries.length) return;
    final entry = week.entries[_index];
    if (!_isArchive && !entry.isAvailable) return;
    final requestToken = ++_requestToken;
    
    try {
      final photo = await _photography.photoFor(
        day: entry.day,
        verseId: entry.verse.id,
        preferredOrientation: 'portrait',
        textLength: entry.verse.text.length,
        preferredMoods: {entry.verse.theme, 'reflective', 'peaceful'},
      );
      final size = MediaQuery.of(context).size;
      final plan = await _compositions.compose(ScriptureCompositionRequest(
        day: entry.day,
        verseId: entry.verse.id,
        text: entry.verse.text,
        photo: photo,
        availableWidth: size.width,
        availableHeight: size.height,
        reducedMotion: MediaQuery.of(context).disableAnimations,
      ));
      if (!mounted || requestToken != _requestToken) return;
      if (!_isArchive && week.weekStart == _scriptures.current?.weekStart) {
        await _scriptures.markViewed(entry.day);
        _week = _scriptures.current;
      }
      setState(() { _photo = photo; _plan = plan; _renderEntry = entry; });
    } catch (_) {
      if (mounted && requestToken == _requestToken) setState(() { _error = 'This Scripture artwork could not be loaded.'; });
    }
  }

  void _selectDay(int index) {
    final week = _week;
    if (week == null || index < 0 || index > 6) return;
    if (!_isArchive && !week.entries[index].isAvailable) {
      _lockedFeedback(index);
      return;
    }
    if (index == _index && _plan != null) return;
    setState(() { _index = index; _error = null; });
    _prepareArtwork();
  }

  void _move(int delta) {
    final target = _index + delta;
    if (target < 0 || target > 6) return;
    _selectDay(target);
  }

  void _lockedFeedback(int index) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${_days[index].toLowerCase()}’s Scripture will open when that day arrives.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1700),
        backgroundColor: const Color(0xFF282725),
      ));
  }

  Future<void> _openArchive() async {
    final archives = _scriptures.archive;
    if (archives.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Your previous weeks will appear here as new weeks begin.'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    final WeeklyScriptureCollection? selected;
    if (_isDesktop) {
      selected = await WayNorthDesktopTransitions.showExperienceDialog<WeeklyScriptureCollection>(
        context: context,
        barrierLabel: 'Close previous weeks',
        builder: (dialogContext) => Dialog(
          backgroundColor: const Color(0xFF171715),
          insetPadding: const EdgeInsets.symmetric(horizontal: 36, vertical: 28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: Colors.white.withOpacity(.09))),
          child: SizedBox(width: 520, child: _archivePicker(archives)),
        ),
      );
    } else {
      selected = await showModalBottomSheet<WeeklyScriptureCollection>(
        context: context,
        backgroundColor: const Color(0xFF171715),
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        builder: (_) => SafeArea(child: _mobileArchivePicker(archives)),
      );
    }
    if (selected == null || !mounted) return;
    setState(() { _week = selected; _isArchive = true; _index = 0; _error = null; });
    await _prepareArtwork();
  }

  Widget _mobileArchivePicker(List<WeeklyScriptureCollection> archives) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)))),
      const SizedBox(height: 22),
      const Text('PREVIOUS WEEKS', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      const Text('Your Scripture journey', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      SizedBox(height: 360, child: ListView.separated(
        shrinkWrap: true,
        itemCount: archives.length,
        separatorBuilder: (_, __) => const Divider(color: Colors.white12, height: 1),
        itemBuilder: (context, i) {
          final week = archives[i];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(backgroundColor: Color(0xFF35302D), child: Icon(WayNorthIcons.bookOpenText, color: Color(0xFFF2A08C), size: 19)),
            title: Text(_weekLabel(week.weekStart), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            subtitle: Text('${week.entries.length} daily editions', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            trailing: const Icon(WayNorthIcons.caretRight, color: Colors.white38, size: 14),
            onTap: () => Navigator.pop(context, week),
          );
        },
      )),
    ]),
  );

  Widget _archivePicker(List<WeeklyScriptureCollection> archives) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 34, height: 3, decoration: BoxDecoration(color: const Color(0xFFC6A490), borderRadius: BorderRadius.circular(4))),
        const Spacer(),
        if (_isDesktop) IconButton(tooltip: 'Close archive', onPressed: () => Navigator.pop(context), icon: const Icon(WayNorthIcons.x, color: Colors.white54, size: 19)),
      ]),
      const SizedBox(height: 15),
      const Text('PREVIOUS WEEKS', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      const Text('Your Scripture journey', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('Return to a previous week and revisit its daily editions.', style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.45)),
      const SizedBox(height: 17),
      SizedBox(height: 350, child: ListView.separated(
        shrinkWrap: true,
        itemCount: archives.length,
        separatorBuilder: (_, __) => const Divider(color: Colors.white12, height: 1),
        itemBuilder: (context, i) {
          final week = archives[i];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
            leading: const CircleAvatar(backgroundColor: Color(0xFF35302D), child: Icon(WayNorthIcons.bookOpenText, color: Color(0xFFF2A08C), size: 19)),
            title: Text(_weekLabel(week.weekStart), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            subtitle: Text('${week.entries.length} daily editions', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            trailing: const Icon(WayNorthIcons.caretRight, color: Colors.white38, size: 14),
            onTap: () => Navigator.pop(context, week),
          );
        },
      )),
    ]),
  );

  void _returnToCurrentWeek() {
    final current = _scriptures.current;
    if (current == null) return;
    setState(() { _week = current; _isArchive = false; _index = current.currentIndex; _error = null; });
    _prepareArtwork();
  }

  @override
  Widget build(BuildContext context) {
    final week = _week;
    final entry = week == null ? null : week.entries[_index];
    final reached = week?.availableCount ?? 0;
    return Scaffold(
      backgroundColor: const Color(0xFF10100F),
      body: SafeArea(child: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFC6A490)))
          : Column(children: [
              _desktopReveal(_header(week, reached), start: 0.00, end: .58, from: const Offset(0, -.025)),
              _desktopReveal(_progress(week), start: .10, end: .72),
              Expanded(child: _desktopReveal(
                entry == null ? const SizedBox.shrink() : _artworkStage(entry),
                start: .16, end: 1.0, from: const Offset(0, .025),
              )),
              _desktopReveal(_footer(week, reached), start: .30, end: 1.0),
            ])),
    );
  }

  Widget _header(WeeklyScriptureCollection? week, int reached) => Padding(
    padding: const EdgeInsets.fromLTRB(17, 10, 17, 10),
    child: Row(children: [
      _roundButton(WayNorthIcons.x, 'Close Scripture status', () => Navigator.pop(context)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('WAY / NORTH', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 2.8, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(_isArchive ? 'A week remembered' : 'Your week in Scripture', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
      ])),
      if (_isArchive) _roundButton(WayNorthIcons.calendarCheck, 'Return to this week', _returnToCurrentWeek),
      const SizedBox(width: 7),
      _roundButton(WayNorthIcons.clockCounterClockwise, 'Previous weeks', _openArchive),
    ]),
  );

  Widget _progress(WeeklyScriptureCollection? week) => Padding(
    padding: const EdgeInsets.fromLTRB(17, 4, 17, 13),
    child: Column(children: [
      Row(children: List.generate(7, (i) {
        final available = _isArchive || (week?.entries[i].isAvailable ?? false);
        final viewed = week?.entries[i].viewed ?? false;
        final selected = i == _index;
        return Expanded(child: Padding(
          padding: EdgeInsets.only(right: i == 6 ? 0 : 4),
          child: Column(children: [
            GestureDetector(
              onTap: () => _selectDay(i),
              child: AnimatedContainer(
                duration: Duration(milliseconds: _isDesktop ? 280 : 240),
                curve: Curves.easeOutCubic,
                height: _isDesktop && selected ? 4.5 : 3.5,
                decoration: BoxDecoration(
                  color: !available ? Colors.white.withOpacity(.16) : (viewed ? const Color(0xFFC6A490) : (selected ? Colors.white : Colors.white.withOpacity(.55))),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_isDesktop)
              Tooltip(
                message: available ? 'Open ${_days[i].toLowerCase()}’s Scripture' : '${_days[i].toLowerCase()}’s Scripture is not available yet',
                child: Semantics(
                  button: true,
                  selected: selected,
                  enabled: available,
                  label: '${_days[i]}, ${available ? (viewed ? 'viewed' : 'available') : 'locked'}',
                  child: InkWell(
                    onTap: () => _selectDay(i),
                    borderRadius: BorderRadius.circular(5),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        style: TextStyle(
                          color: !available ? Colors.white24 : (selected ? Colors.white : Colors.white54),
                          fontSize: selected ? 8.0 : 7.0,
                          letterSpacing: selected ? .25 : 0,
                          fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                        ),
                        child: Text(_days[i]),
                      ),
                    ),
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: () => _selectDay(i),
                child: Text(_days[i], style: TextStyle(
                  color: !available ? Colors.white24 : (selected ? Colors.white : Colors.white54),
                  fontSize: 7.0, letterSpacing: 0, fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                )),
              ),
          ]),
        ));
      })),
    ]),
  );

  Widget _artworkStage(DailyScriptureEntry entry) {
    final displayEntry = _renderEntry ?? entry;
    final photo = _photo;
    final plan = _plan;
    if (_error != null) return Center(child: Text(_error!, style: const TextStyle(color: Colors.white70)));
    if (photo == null || plan == null || _renderEntry == null) {
      return const Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFC6A490))));
    }
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final artwork = ScriptureEditorialArtwork(
      key: ValueKey('${displayEntry.day}-${displayEntry.verse.id}'),
      imageAsset: photo.asset,
      scripture: displayEntry.verse.text,
      reference: '${displayEntry.verse.reference}  ·  ${displayEntry.verse.translation}',
      plan: plan,
      imageAlignment: Alignment(photo.focalX * 2 - 1, photo.focalY * 2 - 1),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Focus(
          autofocus: _isDesktop,
          onKeyEvent: (node, event) {
            if (!_isDesktop || event is! KeyDownEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              _move(-1);
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
              _move(1);
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final width = MediaQuery.of(context).size.width;
            if (details.localPosition.dx < width * .42) _move(-1); else _move(1);
          },
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity < -80) _move(1); else if (velocity > 80) _move(-1);
          },
          child: Stack(fit: StackFit.expand, children: [
            AnimatedBuilder(
              animation: _ambient,
              builder: (_, child) => Transform.scale(
                scale: reduceMotion ? 1 : 1.0 + (_ambient.value * .025),
                child: child,
              ),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: reduceMotion ? 0 : _motionDuration(plan.motion)),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(begin: _motionOffset(plan.motion), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
                  Widget animated = FadeTransition(opacity: animation, child: SlideTransition(position: slide, child: child));
                  if (plan.motion == 'scale-fade' || plan.motion == 'dropcap-expand' || plan.motion == 'letterform-reveal') {
                    animated = ScaleTransition(scale: Tween<double>(begin: .94, end: 1).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack)), child: animated);
                  }
                  return animated;
                },
                child: artwork,
              ),
            ),
            Positioned(left: 0, top: 0, bottom: 0, width: 34, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(.08), Colors.transparent]))))),
            Positioned(right: 0, top: 0, bottom: 0, width: 34, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [Colors.black.withOpacity(.08), Colors.transparent]))))),
            if (_isDesktop) ...[
              Positioned(left: 17, top: 0, bottom: 0, child: Center(child: _stageArrow(WayNorthIcons.caretLeft, 'Previous day', () => _move(-1)))),
              Positioned(right: 17, top: 0, bottom: 0, child: Center(child: _stageArrow(WayNorthIcons.caretRight, 'Next day', () => _move(1)))),
              Positioned(left: 0, right: 0, bottom: 13, child: IgnorePointer(child: Center(child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.black.withOpacity(.24), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withOpacity(.12))),
                child: const Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Text('←  PREVIOUS     ·     NEXT  →', style: TextStyle(color: Colors.white70, fontSize: 8, letterSpacing: 1.25, fontWeight: FontWeight.w700))),
              )))),
            ],
          ]),
          ),
        ),
      ),
    );
  }

  Widget _stageArrow(IconData icon, String label, VoidCallback onPressed) => Tooltip(
    message: label,
    child: Material(
      color: Colors.black.withOpacity(.30),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white.withOpacity(.9), size: 23)),
      ),
    ),
  );

  Widget _footer(WeeklyScriptureCollection? week, int reached) => Padding(
    padding: const EdgeInsets.fromLTRB(21, 12, 21, 13),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_isArchive ? _weekLabel(week?.weekStart ?? '') : 'YOUR WEEK IN SCRIPTURE', style: const TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1.8, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('$reached / 7 DAYS REACHED', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: .4)),
      ])),
      if (!_isArchive) const Text('A rhythm, not a score', style: TextStyle(color: Colors.white38, fontSize: 10)),
      if (_isArchive) const Text('ARCHIVE', style: TextStyle(color: Color(0xFFF0A18F), fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _roundButton(IconData icon, String label, VoidCallback onPressed) => Tooltip(
    message: label,
    child: Material(color: Colors.white.withOpacity(.09), shape: const CircleBorder(), child: InkWell(
      customBorder: const CircleBorder(), onTap: onPressed,
      child: SizedBox(width: 38, height: 38, child: Icon(icon, size: 17, color: Colors.white70)),
    )),
  );

  int _motionDuration(String motion) => switch (motion) {
    'slow-drift-fade' || 'depth-parallax' => 1050,
    'line-rise' || 'staggered-words' || 'vertical-reveal' => 820,
    'dropcap-expand' || 'letterform-reveal' => 900,
    'directional-mask' || 'split-reveal' || 'cover-slide' => 760,
    _ => 720,
  };

  Offset _motionOffset(String motion) => switch (motion) {
    'line-rise' || 'staggered-words' => const Offset(0, .075),
    'vertical-reveal' => const Offset(0, .11),
    'directional-mask' || 'cover-slide' => const Offset(.055, 0),
    'split-reveal' => const Offset(-.035, .025),
    'page-unfold' => const Offset(0, .035),
    'dropcap-expand' || 'letterform-reveal' => const Offset(0, .045),
    'depth-parallax' => const Offset(0, .025),
    _ => const Offset(0, .018),
  };

  static String _weekLabel(String key) {
    if (key.length < 10) return 'Previous week';
    final date = DateTime.tryParse(key);
    if (date == null) return 'Previous week';
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final end = date.add(const Duration(days: 6));
    return '${months[date.month - 1]} ${date.day} – ${months[end.month - 1]} ${end.day}, ${end.year}';
  }
}
