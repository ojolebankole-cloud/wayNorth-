import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'waynorth_animated_logo.dart';

/// One uninterrupted launch composition. The logo and welcome card are
/// choreographed in the same route; the completion flag changes only the copy.
class WayNorthLaunchExperience extends StatefulWidget {
  const WayNorthLaunchExperience({super.key, required this.dashboardBuilder});

  final WidgetBuilder dashboardBuilder;

  @override
  State<WayNorthLaunchExperience> createState() =>
      _WayNorthLaunchExperienceState();
}

class _WayNorthLaunchExperienceState extends State<WayNorthLaunchExperience>
    with SingleTickerProviderStateMixin {
  static const _completedKey = 'waynorth_onboarding_welcome_completed_v1';
  bool _loading = true;
  bool _returning = false;
  bool _entering = false;
  int _messageIndex = 0;
  Timer? _cardEntranceDelay;
  bool _cardEntranceTimeReached = false;
  late final AnimationController _cardEntrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final Animation<double> _cardOpacity = CurvedAnimation(
    parent: _cardEntrance,
    curve: const Interval(0, .82, curve: Curves.easeOut),
  );
  late final Animation<Offset> _cardOffset = Tween<Offset>(
    begin: const Offset(0, .045),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _cardEntrance, curve: Curves.easeOutCubic));

  static const _messages = <({String eyebrow, String title, String body})>[
    (
      eyebrow: 'A PLACE TO BEGIN',
      title: 'Make room for what matters.',
      body: 'A quieter space for Scripture, reflection and a faith that grows with you.',
    ),
    (
      eyebrow: 'EXPLORE WITH PURPOSE',
      title: 'Go deeper in your journey.',
      body: 'Discover teachings, stories and thoughtful ways to understand the Bible.',
    ),
    (
      eyebrow: 'GROW AT YOUR OWN PACE',
      title: 'Your journey. Your next step.',
      body: 'Learn, reflect and keep moving forward — wherever the day finds you.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _readLaunchState();
    // Begin while the logo is completing its pullback, rather than waiting
    // for the logo animation to finish. This is intentionally one composition.
    _cardEntranceDelay = Timer(const Duration(milliseconds: 1320), () {
      _cardEntranceTimeReached = true;
      _startCardEntranceWhenReady();
    });
  }

  void _startCardEntranceWhenReady() {
    if (!mounted || _loading || !_cardEntranceTimeReached) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _cardEntrance.value = 1;
    } else if (!_cardEntrance.isAnimating && !_cardEntrance.isCompleted) {
      _cardEntrance.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _cardEntrance.value = 1;
      _cardEntranceDelay?.cancel();
    }
  }

  Future<void> _readLaunchState() async {
    var returning = false;
    try {
      returning = (await SharedPreferences.getInstance()).getBool(_completedKey) ?? false;
    } catch (_) {
      // A preference-store failure must not block entry into the app.
    }
    if (mounted) {
      setState(() {
        _returning = returning;
        _loading = false;
      });
      _startCardEntranceWhenReady();
    }
  }

  Future<void> _enter() async {
    if (_entering || _loading) return;
    setState(() => _entering = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_completedKey, true);
    } catch (_) {
      // Launch remains usable if persistence is unavailable.
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) =>
          widget.dashboardBuilder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    ));
  }

  @override
  void dispose() {
    _cardEntranceDelay?.cancel();
    _cardEntrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? const Color(0xFF171513) : Colors.white;
    final accent = theme.colorScheme.primary;
    final message = _messages[_messageIndex];
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          dark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: background,
        body: LayoutBuilder(builder: (context, constraints) {
          final compact = constraints.maxHeight < 700;
          final horizontal = constraints.maxWidth < 360 ? 16.0 : 22.0;
          return Stack(
            fit: StackFit.expand,
            children: [
              // The colour wash is a soft translucent gradient, not a glass
              // blur: there is no photographic/video layer behind the screen.
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                        colors: [Color(0x1FC6A490), Colors.transparent],
                        stops: [0, .78],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: Padding(
                        // No top SafeArea: the launch artwork intentionally
                        // extends behind the transparent device status bar.
                        padding: EdgeInsets.fromLTRB(
                          28,
                          MediaQuery.paddingOf(context).top * .08,
                          28,
                          0,
                        ),
                        child: WayNorthAnimatedLogo(
                          width: constraints.maxWidth * .54,
                          height: compact ? 180 : 245,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: FadeTransition(
                      opacity: _cardOpacity,
                      child: SlideTransition(
                        position: _cardOffset,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            0,
                            horizontal,
                            (compact ? 12 : 20) + bottomInset,
                          ),
                          child: Container(
                            key: const ValueKey('waynorth_welcome_card'),
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              compact ? 19 : 24,
                              compact ? 16 : 22,
                              compact ? 19 : 24,
                              compact ? 14 : 20,
                            ),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withOpacity(.16),
                                  blurRadius: 26,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            // Keep the card visually absent until launch state
                            // is resolved; never show a loading gauge in the
                            // welcome composition.
                            child: _loading
                                ? const SizedBox.expand()
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          ColorFiltered(
                                            colorFilter: const ColorFilter.mode(
                                              Colors.white,
                                              BlendMode.srcIn,
                                            ),
                                            child: const WayNorthAnimatedLogo(
                                              width: 34,
                                              height: 34,
                                              animate: false,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            'WAY/NORTH',
                                            style: theme.textTheme.labelLarge?.copyWith(
                                              color: Colors.white,
                                              letterSpacing: 2.0,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: compact ? 12 : 18),
                                      Expanded(
                                        child: AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 300),
                                          switchInCurve: Curves.easeOutCubic,
                                          switchOutCurve: Curves.easeIn,
                                          child: _returning
                                              ? _WelcomeMessage(
                                                  key: const ValueKey('returning'),
                                                  eyebrow: 'WELCOME BACK',
                                                  title: 'Good to have you here.',
                                                  body: 'Pick up where your journey with Scripture left off.',
                                                  compact: compact,
                                                )
                                              : _WelcomeMessage(
                                                  key: ValueKey(_messageIndex),
                                                  eyebrow: message.eyebrow,
                                                  title: message.title,
                                                  body: message.body,
                                                  compact: compact,
                                                ),
                                        ),
                                      ),
                                      if (!_returning) ...[
                                        Row(
                                          children: List.generate(
                                            3,
                                            (index) => Expanded(
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 240),
                                                height: 3,
                                                margin: EdgeInsets.only(
                                                  right: index == 2 ? 0 : 7,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: index == _messageIndex
                                                      ? Colors.white
                                                      : Colors.white.withOpacity(.28),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: compact ? 13 : 18),
                                      ] else
                                        SizedBox(height: compact ? 13 : 18),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: _entering
                                                  ? null
                                                  : () {
                                                      if (!_returning &&
                                                          _messageIndex < _messages.length - 1) {
                                                        setState(() => _messageIndex++);
                                                      } else {
                                                        _enter();
                                                      }
                                                    },
                                              style: FilledButton.styleFrom(
                                                backgroundColor: Colors.white,
                                                foregroundColor: accent,
                                                minimumSize: Size.fromHeight(compact ? 46 : 52),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                              ),
                                              child: Text(
                                                !_returning && _messageIndex < _messages.length - 1
                                                    ? 'Continue'
                                                    : 'Enter WAY/NORTH',
                                                style: const TextStyle(fontWeight: FontWeight.w800),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton(
                                            onPressed: _entering ? null : _enter,
                                            child: Text(
                                              'Skip',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(.94),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _WelcomeMessage extends StatelessWidget {
  const _WelcomeMessage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.compact,
  });

  final String eyebrow;
  final String title;
  final String body;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          eyebrow,
          style: textTheme.labelMedium?.copyWith(
            color: Colors.white.withOpacity(.8),
            letterSpacing: 1.7,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: compact ? 8 : 11),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontSize: compact ? 24 : null,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        SizedBox(height: compact ? 6 : 9),
        Text(
          body,
          maxLines: compact ? 3 : 4,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyLarge?.copyWith(
            color: Colors.white.withOpacity(.91),
            fontSize: compact ? 13.5 : null,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
