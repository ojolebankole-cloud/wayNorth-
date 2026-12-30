import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

/// First-run cinematic introduction. This is deliberately separate from the
/// established WayNorthWelcomeScreen and never changes the dashboard.
class WayNorthOnboardingWelcomeScreen extends StatefulWidget {
  const WayNorthOnboardingWelcomeScreen({
    super.key,
    required this.nextScreenBuilder,
  });

  final WidgetBuilder nextScreenBuilder;

  @override
  State<WayNorthOnboardingWelcomeScreen> createState() =>
      _WayNorthOnboardingWelcomeScreenState();
}

enum WayNorthDayPhase { sunrise, sunny, evening, night }

/// Device-local time mapping used by the cinematic welcome background.
WayNorthDayPhase wayNorthDayPhaseAt(DateTime localTime) {
  final minute = localTime.hour * 60 + localTime.minute;
  if (minute >= 5 * 60 && minute < 7 * 60) {
    return WayNorthDayPhase.sunrise;
  }
  if (minute >= 7 * 60 && minute < 16 * 60) {
    return WayNorthDayPhase.sunny;
  }
  if (minute >= 16 * 60 && minute < 19 * 60) {
    return WayNorthDayPhase.evening;
  }
  return WayNorthDayPhase.night;
}

class _WelcomeMessage {
  const _WelcomeMessage(this.eyebrow, this.title, this.body);

  final String eyebrow;
  final String title;
  final String body;
}

class _WayNorthOnboardingWelcomeScreenState
    extends State<WayNorthOnboardingWelcomeScreen>
    with TickerProviderStateMixin {
  static const _completedKey = 'waynorth_onboarding_welcome_completed_v1';
  static const _scenePaths = <WayNorthDayPhase, String>{
    WayNorthDayPhase.sunrise: 'assets/video/onboarding_welcome/sunrise.mp4',
    WayNorthDayPhase.sunny: 'assets/video/onboarding_welcome/sunny_day.mp4',
    WayNorthDayPhase.evening: 'assets/video/onboarding_welcome/evening.mp4',
    WayNorthDayPhase.night: 'assets/video/onboarding_welcome/night.mp4',
  };
  static const _messages = <_WelcomeMessage>[
    _WelcomeMessage(
      'A PLACE TO BEGIN',
      'Make room for what matters.',
      'A quieter space for Scripture, reflection and a faith that grows with you.',
    ),
    _WelcomeMessage(
      'EXPLORE WITH PURPOSE',
      'Go deeper in your journey.',
      'Discover teachings, stories and thoughtful ways to understand the Bible.',
    ),
    _WelcomeMessage(
      'GROW AT YOUR OWN PACE',
      'Your journey. Your next step.',
      'Learn, reflect and keep moving forward — wherever the day finds you.',
    ),
  ];

  late VideoPlayerController _currentVideo;
  VideoPlayerController? _incomingVideo;
  late AnimationController _sceneTransition;
  late AnimationController _messageTransition;
  Timer? _messageTimer;
  Timer? _timeCheckTimer;
  WayNorthDayPhase _phase = wayNorthDayPhaseAt(DateTime.now());
  int _messageIndex = 0;
  bool _videoReady = false;
  bool _finishing = false;
  bool _sceneChanging = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _sceneTransition = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1550),
    );
    _messageTransition = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _configureSystemUi();
    _initialiseCurrentVideo();
    _scheduleMessageAdvance();
    // Check the device clock without requesting location or network access.
    _timeCheckTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _refreshTimeOfDay(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _sceneTransition.duration = Duration.zero;
      _messageTransition.duration = Duration.zero;
    }
  }

  void _configureSystemUi() {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _initialiseCurrentVideo() async {
    final controller = VideoPlayerController.asset(_scenePaths[_phase]!);
    _currentVideo = controller;
    try {
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await controller.play();
      if (mounted) setState(() => _videoReady = true);
    } catch (_) {
      // Keep the cinematic surface and controls usable if video is unavailable.
    }
  }

  void _refreshTimeOfDay() {
    final nextPhase = wayNorthDayPhaseAt(DateTime.now());
    if (nextPhase != _phase) {
      _changeScene(nextPhase);
    }
  }

  Future<void> _changeScene(WayNorthDayPhase nextPhase) async {
    if (_sceneChanging || _finishing || nextPhase == _phase) return;
    _sceneChanging = true;
    final incoming = VideoPlayerController.asset(_scenePaths[nextPhase]!);
    _incomingVideo = incoming;
    try {
      await incoming.setLooping(true);
      await incoming.setVolume(0);
      await incoming.initialize();
      if (!mounted) {
        await incoming.dispose();
        return;
      }
      await incoming.play();
      setState(() {});
      _sceneTransition.forward(from: 0);
      await Future<void>.delayed(
        _reduceMotion ? Duration.zero : const Duration(milliseconds: 1550),
      );
      if (!mounted) return;
      final outgoing = _currentVideo;
      setState(() {
        _currentVideo = incoming;
        _incomingVideo = null;
        _phase = nextPhase;
        _videoReady = true;
      });
      await outgoing.dispose();
    } catch (_) {
      await incoming.dispose();
      if (identical(_incomingVideo, incoming)) _incomingVideo = null;
    } finally {
      _sceneChanging = false;
    }
  }

  void _scheduleMessageAdvance() {
    _messageTimer?.cancel();
    _messageTimer = Timer(const Duration(seconds: 6), _advanceMessage);
  }

  void _advanceMessage() {
    if (_finishing) return;
    _messageTimer?.cancel();
    if (_messageIndex == _messages.length - 1) {
      _finishWelcome();
      return;
    }
    setState(() => _messageIndex++);
    _messageTransition.forward(from: 0);
    _scheduleMessageAdvance();
  }

  Future<void> _finishWelcome() async {
    if (_finishing) return;
    _finishing = true;
    _messageTimer?.cancel();
    _timeCheckTimer?.cancel();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_completedKey, true);
    } catch (_) {
      // Continue gracefully if local persistence is temporarily unavailable.
      // The introduction may be shown again on the next launch in that case.
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: Duration(milliseconds: _reduceMotion ? 0 : 650),
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextScreenBuilder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _timeCheckTimer?.cancel();
    _currentVideo.dispose();
    _incomingVideo?.dispose();
    _sceneTransition.dispose();
    _messageTransition.dispose();
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 700;
    final message = _messages[_messageIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF1C2428),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildVideoStage(),
          _buildProgressiveVideoBlur(),
          // Quiet top scrim protects the photographic scene without turning
          // the full image into a tinted overlay.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 125,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x390D1115),
                      Color(0x120D1115),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  12,
                  18,
                  compact ? 12 : 22,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: _LiquidGlassWelcomeCard(
                    message: message,
                    messageIndex: _messageIndex,
                    compact: compact,
                    transition: _messageTransition,
                    onSkip: _finishWelcome,
                    onNext: _advanceMessage,
                  ),
                ),
              ),
            ),
          ),
          if (_incomingVideo != null)
            _buildSceneTransitionOverlay(),
        ],
      ),
    );
  }

  Widget _buildVideoStage() {
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          _videoSurface(_currentVideo, _videoReady),
          if (_incomingVideo != null)
            AnimatedBuilder(
              animation: _sceneTransition,
              builder: (context, child) => Opacity(
                opacity: Curves.easeInOutCubic.transform(
                  _sceneTransition.value,
                ),
                child: child,
              ),
              child: _videoSurface(_incomingVideo!, true),
            ),
        ],
      ),
    );
  }

  Widget _videoSurface(VideoPlayerController controller, bool ready) {
    if (!ready || !controller.value.isInitialized) {
      return const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF8C9A9A), Color(0xFF293B42)],
          ),
        ),
      );
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }

  /// A live BackdropFilter samples the moving video texture. ShaderMask limits
  /// its contribution to the lower portion and feathers the blur upward.
  Widget _buildProgressiveVideoBlur() {
    // video_player_web uses an HTML platform view rather than a Flutter
    // texture. ImageFiltered cannot sample that DOM surface; avoid mounting a
    // second view of the same HTML video until the dedicated CSS video layer
    // is added for mobile web.
    if (kIsWeb) return const SizedBox.shrink();

    final height = MediaQuery.sizeOf(context).height * .62;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: height,
      child: IgnorePointer(
        child: ClipRect(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0x33000000),
                Color(0xB3000000),
                Colors.black,
              ],
              stops: [0, .20, .48, 1],
            ).createShader(bounds),
            // Filter the video image itself instead of relying on a backdrop
            // read. This keeps the moving ocean/landscape blur attached to the
            // same video frame and avoids blurring unrelated UI layers.
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: 19,
                    sigmaY: 19,
                    tileMode: TileMode.clamp,
                  ),
                  child: _buildVideoContentForBlur(),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00F3E9E2),
                        Color(0x16F3E9E2),
                        Color(0x30D9C0B1),
                        Color(0x50C6A490),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoContentForBlur() {
    return Stack(
      fit: StackFit.expand,
      children: [
        _videoSurface(_currentVideo, _videoReady),
        if (_incomingVideo != null)
          AnimatedBuilder(
            animation: _sceneTransition,
            builder: (context, child) => Opacity(
              opacity: Curves.easeInOutCubic.transform(
                _sceneTransition.value,
              ),
              child: child,
            ),
            child: _videoSurface(_incomingVideo!, true),
          ),
      ],
    );
  }

  Widget _buildSceneTransitionOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _sceneTransition,
          builder: (context, _) {
            final t = _sceneTransition.value;
            final pulse = (1 - (2 * t - 1).abs()).clamp(0.0, 1.0).toDouble();
            final target = wayNorthDayPhaseAt(DateTime.now());
            final treatment = _transitionTreatment(_phase, target, t, pulse);
            return treatment;
          },
        ),
      ),
    );
  }

  Widget _transitionTreatment(
    WayNorthDayPhase from,
    WayNorthDayPhase to,
    double progress,
    double pulse,
  ) {
    // Four deliberately different cinematic treatments rather than one
    // generic cross-fade: dawn bloom, sunset wash, blue-hour veil and horizon
    // glow. They remain restrained so the landscape stays photographic.
    if (from == WayNorthDayPhase.sunrise && to == WayNorthDayPhase.sunny) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, .72),
            radius: 1.12,
            colors: [
              const Color(0xFFFFD58A).withOpacity(pulse * .31),
              const Color(0xFFF5B96F).withOpacity(pulse * .14),
              Colors.transparent,
            ],
            stops: const [0, .48, 1],
          ),
        ),
      );
    }
    if (from == WayNorthDayPhase.sunny && to == WayNorthDayPhase.evening) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              const Color(0xFFFFA66F).withOpacity(pulse * .30),
              const Color(0xFFB96D56).withOpacity(pulse * .17),
              Colors.transparent,
            ],
            stops: const [0, .46, 1],
          ),
        ),
      );
    }
    if (from == WayNorthDayPhase.evening && to == WayNorthDayPhase.night) {
      return Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: const Color(0xFF172B4A).withOpacity(progress * .23),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF263F70).withOpacity(progress * .16),
                  Colors.transparent,
                  const Color(0xFF111E36).withOpacity(progress * .20),
                ],
              ),
            ),
          ),
        ],
      );
    }
    // Night -> sunrise: a soft, low horizon glow that opens upward.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, .88),
          radius: 1.28,
          colors: [
            const Color(0xFFFFD79B).withOpacity(pulse * .32),
            const Color(0xFFEDB978).withOpacity(pulse * .17),
            Colors.transparent,
          ],
          stops: const [0, .38, 1],
        ),
      ),
    );
  }

}

class _LiquidGlassWelcomeCard extends StatelessWidget {
  const _LiquidGlassWelcomeCard({
    required this.message,
    required this.messageIndex,
    required this.compact,
    required this.transition,
    required this.onSkip,
    required this.onNext,
  });

  final _WelcomeMessage message;
  final int messageIndex;
  final bool compact;
  final Animation<double> transition;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  static const _champagne = Color(0xFFC6A490);
  static const _lightChampagne = Color(0xFFE8C8B2);
  static const _deepTaupe = Color(0xFF795D50);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: 27,
          sigmaY: 27,
          tileMode: TileMode.clamp,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xBFFAF6F2),
                Color(0xA6F0E4DC),
                Color(0xA6DCC7BA),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: const Color(0xD9FFFFFF),
              width: 1.15,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x460B1115),
                blurRadius: 38,
                spreadRadius: 1,
                offset: Offset(0, 18),
              ),
              BoxShadow(
                color: Color(0x44FFFFFF),
                blurRadius: 1,
                spreadRadius: 0,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Fine inner rim and a restrained moving specular highlight
              // provide the liquid-glass edge response without a plastic shine.
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(.25),
                          Colors.transparent,
                          const Color(0x1F795D50),
                        ],
                        stops: const [0, .30, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 23 : 27,
                  compact ? 22 : 26,
                  compact ? 23 : 27,
                  compact ? 18 : 22,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/brand/waynorth_logo.png',
                          width: 35,
                          height: 35,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'WAY/NORTH',
                          style: TextStyle(
                            color: _deepTaupe,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.35,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 18 : 22),
                    AnimatedBuilder(
                      animation: transition,
                      builder: (context, child) => Opacity(
                        opacity: Curves.easeOut.transform(transition.value),
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            9 * (1 - Curves.easeOut.transform(transition.value)),
                          ),
                          child: child,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            message.eyebrow,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _champagne,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.1,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            message.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _deepTaupe,
                              fontSize: compact ? 24 : 27,
                              height: 1.12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            message.body,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF6F5B51),
                              fontSize: 13,
                              height: 1.55,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: compact ? 18 : 23),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final selected = index == messageIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: selected ? 24 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: selected
                                ? _champagne
                                : _deepTaupe.withOpacity(.24),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: compact ? 16 : 20),
                    Row(
                      children: [
                        TextButton(
                          onPressed: onSkip,
                          style: TextButton.styleFrom(
                            foregroundColor: _deepTaupe.withOpacity(.82),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 12,
                            ),
                          ),
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: onNext,
                          style: FilledButton.styleFrom(
                            backgroundColor: _deepTaupe,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 13,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                messageIndex == 2 ? 'Continue' : 'Next',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
