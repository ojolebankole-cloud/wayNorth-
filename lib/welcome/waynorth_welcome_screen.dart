import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Cinematic first-run surface. The existing dashboard remains untouched and is
/// opened from Skip / Continue. Desktop and mobile share the same video stage.
class WayNorthWelcomeScreen extends StatefulWidget {
  const WayNorthWelcomeScreen({super.key, required this.dashboardBuilder});

  final WidgetBuilder dashboardBuilder;

  @override
  State<WayNorthWelcomeScreen> createState() => _WayNorthWelcomeScreenState();
}

class _WayNorthWelcomeScreenState extends State<WayNorthWelcomeScreen>
    with TickerProviderStateMixin {
  late final VideoPlayerController _video;
  late final AnimationController _ambient;
  bool _videoReady = false;
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    _configureWelcomeSystemUi();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _video = VideoPlayerController.asset('assets/video/welcome_cross_hill.mp4');
    _initialiseVideo();
  }

  void _configureWelcomeSystemUi() {
    // The welcome experience is intentionally immersive on phones: the
    // operating-system status bar must not sit over the artwork or header.
    // Desktop and browser layouts keep their normal system/window chrome.
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: const [],
      );
    }
  }

  Future<void> _initialiseVideo() async {
    try {
      await _video.setLooping(true);
      await _video.setVolume(0);
      await _video.initialize();
      if (!mounted) return;
      await _video.play();
      if (mounted) setState(() => _videoReady = true);
    } catch (_) {
      // The bundled poster remains visible if a platform video backend is unavailable.
    }
  }

  @override
  void dispose() {
    _video.dispose();
    _ambient.dispose();
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      // Restore the normal app chrome when the welcome route is dismissed.
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _enter() {
    if (_entered) return;
    _entered = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 620),
        pageBuilder: (routeContext, __, ___) =>
            widget.dashboardBuilder(routeContext),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final desktop = size.width >= 850;

    return Scaffold(
      backgroundColor: const Color(0xFF9A8178),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (desktop)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFB9A39B),
                      Color(0xFFA18A81),
                      Color(0xFF8E756C),
                    ],
                  ),
                ),
              ),
            )
          else
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFB9A39B),
                      Color(0xFFA18A81),
                      Color(0xFF8E756C),
                    ],
                  ),
                ),
              ),
            ),
          Center(
            child: desktop
                ? ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1230,
                      maxHeight: 720,
                    ),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x38000000),
                            blurRadius: 34,
                            spreadRadius: 1,
                            offset: Offset(0, 18),
                          ),
                        ],
                      ),
                      child: AspectRatio(
                        aspectRatio: 1.708,
                        child: _WelcomeCanvas(
                          desktop: true,
                          video: _video,
                          videoReady: _videoReady,
                          ambient: _ambient,
                          onSkip: _enter,
                          onContinue: _enter,
                        ),
                      ),
                    ),
                  )
                : SizedBox.expand(
                    child: _WelcomeCanvas(
                      desktop: false,
                      video: _video,
                      videoReady: _videoReady,
                      ambient: _ambient,
                      onSkip: _enter,
                      onContinue: _enter,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCanvas extends StatelessWidget {
  const _WelcomeCanvas({
    required this.desktop,
    required this.video,
    required this.videoReady,
    required this.ambient,
    required this.onSkip,
    required this.onContinue,
  });

  final bool desktop;
  final VideoPlayerController video;
  final bool videoReady;
  final Animation<double> ambient;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final headerHeight = desktop ? height * .114 : height * .105;

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The existing welcome video remains the full-bleed moving stage.
              Positioned.fill(
                child: _VideoStage(video: video, ready: videoReady),
              ),

              if (desktop) ...[
                // The lower glass treatment is a broad, soft curved veil.
                // BackdropFilter keeps the moving footage visible underneath.
                Positioned(
                  left: -width * .06,
                  right: -width * .06,
                  top: height * .55,
                  height: height * .75,
                  child: ClipPath(
                    clipper: _BottomVeilClipper(),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 29, sigmaY: 29),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, .22, .58, 1],
                            colors: [
                              Color(0x08F1E5DE),
                              Color(0x32E9D9D0),
                              Color(0x77D2B7A9),
                              Color(0xA6B18B7B),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Full-height left glass rail, blurred from the video itself.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: width * .21,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 27, sigmaY: 27),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2EAE5).withOpacity(.43),
                          border: Border(
                            right: BorderSide(
                              color: Colors.white.withOpacity(.27),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Warm translucent header and fine divider across the canvas.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: headerHeight,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 19, sigmaY: 19),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F0EC).withOpacity(.82),
                          border: Border(
                            bottom: BorderSide(
                              color: const Color(0xFF6F574C).withOpacity(.15),
                              width: 1,
                            ),
                          ),
                        ),
                        child: _Header(desktop: true, onSkip: onSkip),
                      ),
                    ),
                  ),
                ),

                // Reference-like centre alignment: the left rail does not
                // displace the main headline or the lower circular instrument.
                Positioned(
                  left: 0,
                  right: 0,
                  top: headerHeight + height * .53,
                  child: _HeroCopy(desktop: true),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: height * .29,
                  child: _DesktopJourneyGauge(
                    ambient: ambient,
                    onBack: onSkip,
                    onContinue: onContinue,
                  ),
                ),
              ] else ...[
                // Mobile keeps its established full-screen treatment.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: headerHeight,
                  child: _Header(desktop: false, onSkip: onSkip),
                ),
                // A full-width photographic glass veil replaces the old
                // oversized oval. The gradient fades in gradually so there is
                // no visible curved edge or hard panel boundary; the live
                // welcome video remains visible and moving beneath it.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: height * .43,
                  child: ClipRect(
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black,
                          Colors.black,
                        ],
                        stops: [0, .30, 1],
                      ).createShader(bounds),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0, .13, .42, .74, 1],
                              colors: [
                                Color(0x08F2E8E1),
                                Color(0x20EBDDD5),
                                Color(0x43D9C2B6),
                                Color(0x65C8A99A),
                                Color(0x79B99786),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: headerHeight + 20,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFF4EFEB).withOpacity(.90),
                            const Color(0xFFF4EFEB).withOpacity(.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: width * .055,
                  right: width * .055,
                  top: headerHeight + height * .43,
                  child: _HeroCopy(desktop: false),
                ),
                Positioned(
                  left: width * .06,
                  right: width * .06,
                  bottom: height * .085,
                  height: height * .235,
                  child: _MobileJourneyGauge(
                    ambient: ambient,
                    onBack: onSkip,
                    onContinue: onContinue,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _VideoStage extends StatelessWidget {
  const _VideoStage({required this.video, required this.ready});

  final VideoPlayerController video;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/welcome/cross_hill_poster.jpg',
            fit: BoxFit.cover,
          ),
          if (ready)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: video.value.size.width,
                height: video.value.size.height,
                child: VideoPlayer(video),
              ),
            ),
          // A restrained warm colour grade keeps the footage cohesive with
          // the taupe/champagne glass surfaces without obscuring the video.
          const ColoredBox(color: Color(0x1FB99A89)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.desktop, required this.onSkip});

  final bool desktop;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: desktop ? 20 : 22),
      child: Row(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/brand/waynorth_logo.png',
                width: desktop ? 31 : 42,
                height: desktop ? 31 : 42,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 8),
              Text(
                'WAY/NORTH',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  color: desktop ? const Color(0xFF302923) : const Color(0xFF795D50),
                  fontSize: desktop ? 19 : 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.75,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (desktop) ...[
            const _HeaderItem('Journey', active: true),
            const SizedBox(width: 9),
            const _HeaderItem('Scripture'),
            const SizedBox(width: 9),
            const _HeaderItem('Community'),
            const SizedBox(width: 9),
            const _HeaderItem('Settings'),
            const SizedBox(width: 16),
          ],
          _PillButton(label: 'Skip', onTap: onSkip, desktop: desktop),
        ],
      ),
    );
  }
}

class _HeaderItem extends StatelessWidget {
  const _HeaderItem(this.label, {this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: active ? Colors.white.withOpacity(.94) : Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0xFF6F574C).withOpacity(.07),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: const Color(0xFF332B26).withOpacity(.94),
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.onTap,
    required this.desktop,
  });

  final String label;
  final VoidCallback onTap;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(.96),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: desktop ? 17 : 25,
            vertical: desktop ? 8 : 12,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              color: const Color(0xFF292421),
              fontSize: desktop ? 12 : 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ProgressDash(active: false),
            const SizedBox(width: 7),
            _ProgressDash(active: true),
            const SizedBox(width: 7),
            _ProgressDash(active: false),
          ],
        ),
        SizedBox(height: desktop ? 19 : 27),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: desktop ? 38 : 8),
          child: Text(
            'Draw Near.\nWalk in His Light.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: desktop ? 'Manrope' : null,
              color: Colors.white.withOpacity(desktop ? .97 : .96),
              fontSize: desktop ? 24 : 30,
              height: 1.17,
              letterSpacing: -.8,
              fontWeight: desktop ? FontWeight.w600 : FontWeight.w500,
              shadows: const [
                Shadow(
                  color: Color(0x55000000),
                  blurRadius: 15,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressDash extends StatelessWidget {
  const _ProgressDash({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      width: active ? 28 : 17,
      height: 2,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(active ? .98 : .62),
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [
          BoxShadow(color: Color(0x30000000), blurRadius: 3),
        ],
      ),
    );
  }
}

class _DesktopJourneyGauge extends StatelessWidget {
  const _DesktopJourneyGauge({
    required this.ambient,
    required this.onBack,
    required this.onContinue,
  });

  final Animation<double> ambient;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gaugeHeight = constraints.maxHeight;
        final sideInset = constraints.maxWidth * .31;
        final scaledValueSize = gaugeHeight * .28;
        final valueSize = scaledValueSize < 58.0 ? scaledValueSize : 58.0;

        return AnimatedBuilder(
          animation: ambient,
          builder: (context, _) {
            return CustomPaint(
              painter: _DesktopJourneyGaugePainter(phase: ambient.value),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: gaugeHeight * .54,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '01',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            color: const Color(0xFF302923),
                            fontSize: valueSize,
                            height: .91,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -3.2,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'BEGIN YOUR JOURNEY',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            color: const Color(0xFF403832).withOpacity(.88),
                            fontSize: 8.5,
                            letterSpacing: 1.05,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: sideInset,
                    bottom: 20,
                    child: _CircleControl(
                      icon: Icons.chevron_left_rounded,
                      onTap: onBack,
                      desktop: true,
                    ),
                  ),
                  Positioned(
                    right: sideInset,
                    bottom: 20,
                    child: _CircleControl(
                      icon: Icons.check_rounded,
                      onTap: onContinue,
                      desktop: true,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MobileJourneyGauge extends StatelessWidget {
  const _MobileJourneyGauge({
    required this.ambient,
    required this.onBack,
    required this.onContinue,
  });

  final Animation<double> ambient;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final valueSize =
            (constraints.maxWidth * .105).clamp(44.0, 72.0).toDouble();
        return AnimatedBuilder(
          animation: ambient,
          builder: (context, _) {
            return CustomPaint(
              painter: _MobileJourneyGaugePainter(phase: ambient.value),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: 68,
                    child: Align(
                      alignment: const Alignment(0, .72),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '01',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              color: const Color(0xFF342A25),
                              fontSize: valueSize,
                              height: .98,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -3,
                            ),
                          ),
                          Text(
                            'BEGIN YOUR JOURNEY',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              color: const Color(0xFF493A32).withOpacity(.88),
                              fontSize: 9,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: _CircleControl(
                      icon: Icons.chevron_left_rounded,
                      onTap: onBack,
                      desktop: false,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _CircleControl(
                      icon: Icons.check_rounded,
                      onTap: onContinue,
                      desktop: false,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({
    required this.icon,
    required this.onTap,
    required this.desktop,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final diameter = desktop ? 43.0 : 49.0;
    return Material(
      color: Colors.white.withOpacity(.96),
      shape: const CircleBorder(),
      elevation: desktop ? 1.5 : 0,
      shadowColor: const Color(0x33000000),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: Icon(
            icon,
            color: desktop ? const Color(0xFF51463F) : const Color(0xFF795D50),
            size: desktop ? 23 : 25,
          ),
        ),
      ),
    );
  }
}

class _DesktopJourneyGaugePainter extends CustomPainter {
  _DesktopJourneyGaugePainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width * .252;
    final center = Offset(size.width / 2, radius + size.height * .155);
    const startAngle = math.pi * 1.13;
    const sweepAngle = math.pi * .74;

    final outerArc = Paint()
      ..color = Colors.white.withOpacity(.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;
    final innerArc = Paint()
      ..color = Colors.white.withOpacity(.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      outerArc,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * .87),
      startAngle,
      sweepAngle,
      false,
      innerArc,
    );

    final tickPaint = Paint()
      ..color = Colors.white.withOpacity(.73)
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    const tickCount = 82;
    for (var index = 0; index <= tickCount; index++) {
      final fraction = index / tickCount;
      final angle = startAngle + sweepAngle * fraction;
      final breathing =
          (math.sin(fraction * math.pi * 2 + phase * math.pi * 2) + 1) * .5;
      final innerRadius = radius * (.915 + breathing * .004);
      final outerRadius = radius * (.972 + breathing * .004);
      final start = Offset(
        center.dx + math.cos(angle) * innerRadius,
        center.dy + math.sin(angle) * innerRadius,
      );
      final end = Offset(
        center.dx + math.cos(angle) * outerRadius,
        center.dy + math.sin(angle) * outerRadius,
      );
      canvas.drawLine(start, end, tickPaint);
    }

    _drawScaleLabel(
      canvas,
      '01',
      Offset(
        center.dx + math.cos(math.pi * 1.37) * radius * .88,
        center.dy + math.sin(math.pi * 1.37) * radius * .88,
      ),
    );
    _drawScaleLabel(
      canvas,
      '03',
      Offset(
        center.dx + math.cos(math.pi * 1.63) * radius * .88,
        center.dy + math.sin(math.pi * 1.63) * radius * .88,
      ),
    );

    final markerAngle = math.pi * 1.5;
    final marker = Offset(
      center.dx + math.cos(markerAngle) * radius * .87,
      center.dy + math.sin(markerAngle) * radius * .87,
    );
    canvas.drawCircle(
      marker,
      7.2,
      Paint()..color = Colors.white.withOpacity(.18),
    );
    canvas.drawCircle(marker, 5.2, Paint()..color = Colors.white);
  }

  void _drawScaleLabel(Canvas canvas, String label, Offset position) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: const Color(0xFF403832).withOpacity(.75),
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          letterSpacing: .1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset(position.dx - text.width / 2, position.dy - text.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _DesktopJourneyGaugePainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}

class _MobileJourneyGaugePainter extends CustomPainter {
  _MobileJourneyGaugePainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width * .51;
    final center = Offset(size.width / 2, radius + size.height * .16);
    final outer = Paint()
      ..color = Colors.white.withOpacity(.50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final inner = Paint()
      ..color = Colors.white.withOpacity(.86)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.13,
      math.pi * .74,
      false,
      outer,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * .87),
      math.pi * 1.13,
      math.pi * .74,
      false,
      inner,
    );

    final ticks = Paint()
      ..color = Colors.white.withOpacity(.64)
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    const count = 82;
    for (var index = 0; index <= count; index++) {
      final fraction = index / count;
      final angle = math.pi * 1.13 + math.pi * .74 * fraction;
      final pulse =
          (math.sin(fraction * math.pi * 2 + phase * math.pi * 2) + 1) * .5;
      final innerRadius = radius * (.925 + pulse * .006);
      final outerRadius = radius * (.965 + pulse * .006);
      final start = Offset(
        center.dx + math.cos(angle) * innerRadius,
        center.dy + math.sin(angle) * innerRadius,
      );
      final end = Offset(
        center.dx + math.cos(angle) * outerRadius,
        center.dy + math.sin(angle) * outerRadius,
      );
      canvas.drawLine(start, end, ticks);
    }

    _drawMobileScaleLabel(
      canvas,
      '01',
      Offset(
        center.dx + math.cos(math.pi * 1.37) * radius * .88,
        center.dy + math.sin(math.pi * 1.37) * radius * .88,
      ),
    );
    _drawMobileScaleLabel(
      canvas,
      '03',
      Offset(
        center.dx + math.cos(math.pi * 1.63) * radius * .88,
        center.dy + math.sin(math.pi * 1.63) * radius * .88,
      ),
    );

    final marker = Offset(
      center.dx,
      center.dy - radius * .87,
    );
    canvas.drawCircle(marker, 5.5, Paint()..color = Colors.white);
  }

  void _drawMobileScaleLabel(Canvas canvas, String label, Offset position) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Manrope',
          color: const Color(0xFF493A32).withOpacity(.82),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset(position.dx - text.width / 2, position.dy - text.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _MobileJourneyGaugePainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}

class _BottomVeilClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, size.height * .34)
      ..cubicTo(
        size.width * .20,
        size.height * .13,
        size.width * .80,
        size.height * .13,
        size.width,
        size.height * .34,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _BottomVeilClipper oldClipper) => false;
}
