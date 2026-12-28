import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';


/// Cinematic first-run surface. The existing dashboard remains untouched and is
/// opened from Skip / Continue. Desktop and mobile share the same visual system.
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
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _video = VideoPlayerController.asset('assets/video/welcome_cross_hill.mp4');
    _initialiseVideo();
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
      // Keep the bundled poster visible if a platform video backend is unavailable.
    }
  }

  @override
  void dispose() {
    _video.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _enter() {
    if (_entered) return;
    _entered = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 620),
        pageBuilder: (routeContext, __, ___) => widget.dashboardBuilder(routeContext),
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
      backgroundColor: const Color(0xFF9D8176),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Soft, full-bleed environmental layer visible around the app canvas.
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcome/cross_hill_poster.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 34, sigmaY: 34),
              child: Container(color: const Color(0xFF8D7067).withOpacity(.50)),
            ),
          ),
          Center(
            child: desktop
                ? ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1230, maxHeight: 720),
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
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: SizedBox.expand(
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
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final headerHeight = desktop ? h * .114 : h * .105;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // One continuous moving image is the stage, not a video card.
            Positioned.fill(child: _VideoStage(video: video, ready: videoReady)),
            // Left pane is a true backdrop blur over the moving footage.
            if (desktop)
              Positioned(
                left: 0,
                top: headerHeight,
                bottom: 0,
                width: w * .21,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 29, sigmaY: 29),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2EAE5).withOpacity(.48),
                        border: Border(
                          right: BorderSide(
                            color: Colors.white.withOpacity(.22),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // The header is a quiet translucent strip spanning the full canvas.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: headerHeight,
              child: _Header(desktop: desktop, onSkip: onSkip),
            ),
            // The lower dome is a blurred, curved glass veil, not a flat gradient.
            Positioned(
              left: desktop ? w * .20 : -w * .12,
              right: desktop ? w * .20 : -w * .12,
              bottom: -h * (desktop ? .43 : .37),
              height: h * (desktop ? .78 : .72),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFE9D9D0).withOpacity(.10),
                          const Color(0xFFD2B7A9).withOpacity(.47),
                          const Color(0xFF9A6654).withOpacity(.66),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // A delicate top fade keeps the header legible without a hard bar.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: headerHeight + (desktop ? 12 : 20),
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
            // Main content is aligned to the right of the desktop glass rail.
            Positioned(
              left: desktop ? w * .21 : w * .055,
              right: desktop ? 0 : w * .055,
              top: headerHeight + (desktop ? h * .47 : h * .43),
              child: _HeroCopy(desktop: desktop),
            ),
            Positioned(
              left: desktop ? w * .21 : w * .06,
              right: desktop ? 0 : w * .06,
              bottom: desktop ? h * .025 : h * .025,
              height: h * (desktop ? .255 : .245),
              child: _DomeGauge(
                desktop: desktop,
                ambient: ambient,
                onBack: onSkip,
                onContinue: onContinue,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _VideoStage extends StatelessWidget {
  const _VideoStage({required this.video, required this.ready});
  final VideoPlayerController video;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      Image.asset('assets/images/welcome/cross_hill_poster.jpg', fit: BoxFit.cover),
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
      // Slight warm grade matches the muted champagne/stone reference.
      Container(color: const Color(0xFFB99A89).withOpacity(.12)),
    ]);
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
      child: Row(children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Image.asset(
            'assets/brand/waynorth_compass_logo.png',
            width: desktop ? 29 : 31,
            height: desktop ? 29 : 31,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 7),
          Text(
            'WAY/NORTH',
            style: TextStyle(
              color: const Color(0xFF795D50),
              fontSize: desktop ? 19 : 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
        ]),
        const Spacer(),
        if (desktop) ...[
          const _HeaderItem('Journey', active: true),
          const SizedBox(width: 18),
          const _HeaderItem('Scripture'),
          const SizedBox(width: 18),
          const _HeaderItem('Community'),
          const SizedBox(width: 18),
          const _HeaderItem('Settings'),
          const SizedBox(width: 22),
        ],
        _PillButton(label: 'Skip', onTap: onSkip, desktop: desktop),
      ]),
    );
  }
}

class _HeaderItem extends StatelessWidget {
  const _HeaderItem(this.label, {this.active = false});
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: active ? Colors.white.withOpacity(.92) : Colors.transparent,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(label, style: TextStyle(
      fontSize: 12,
      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
      color: const Color(0xFF38312D).withOpacity(.88),
    )),
  );
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onTap, required this.desktop});
  final String label;
  final VoidCallback onTap;
  final bool desktop;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withOpacity(.94),
    borderRadius: BorderRadius.circular(30),
    child: InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: desktop ? 17 : 19, vertical: desktop ? 8 : 10),
        child: Text(label, style: const TextStyle(
          color: Color(0xFF292421), fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    ),
  );
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.desktop});
  final bool desktop;
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _ProgressDash(active: false), const SizedBox(width: 7),
      _ProgressDash(active: true), const SizedBox(width: 7),
      _ProgressDash(active: false),
    ]),
    SizedBox(height: desktop ? 19 : 27),
    Padding(
      padding: EdgeInsets.symmetric(horizontal: desktop ? 38 : 8),
      child: Text(
        'Draw Near.\nWalk in His Light.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white.withOpacity(.96),
          fontSize: desktop ? 24 : 30,
          height: 1.17,
          letterSpacing: -.8,
          fontWeight: FontWeight.w500,
          shadows: const [Shadow(color: Color(0x55000000), blurRadius: 14, offset: Offset(0, 2))],
        ),
      ),
    ),
  ]);
}

class _ProgressDash extends StatelessWidget {
  const _ProgressDash({required this.active});
  final bool active;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 260),
    width: active ? 28 : 17,
    height: 2,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(active ? .96 : .55),
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

class _DomeGauge extends StatelessWidget {
  const _DomeGauge({
    required this.desktop,
    required this.ambient,
    required this.onBack,
    required this.onContinue,
  });
  final bool desktop;
  final Animation<double> ambient;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ambient,
      builder: (context, _) => CustomPaint(
        painter: _DomePainter(phase: ambient.value),
        child: Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: desktop ? 48 : 58,
            child: Column(children: [
              Text('01', style: TextStyle(
                color: const Color(0xFF795D50),
                fontSize: desktop ? 55 : 68,
                height: .98,
                fontWeight: FontWeight.w500,
                letterSpacing: -3,
              )),
              Text('BEGIN YOUR JOURNEY', style: TextStyle(
                color: const Color(0xFFA9826E).withOpacity(.76),
                fontSize: desktop ? 8 : 9,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              )),
            ]),
          ),
          Positioned(
            left: desktop ? w(context) * .14 : 0,
            bottom: desktop ? 4 : 0,
            child: _CircleControl(icon: Icons.chevron_left_rounded, onTap: onBack, desktop: desktop),
          ),
          Positioned(
            right: desktop ? w(context) * .14 : 0,
            bottom: desktop ? 4 : 0,
            child: _CircleControl(icon: Icons.check_rounded, onTap: onContinue, desktop: desktop),
          ),
        ]),
      ),
    );
  }

  double w(BuildContext context) => MediaQuery.sizeOf(context).width;
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({required this.icon, required this.onTap, required this.desktop});
  final IconData icon;
  final VoidCallback onTap;
  final bool desktop;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withOpacity(.95),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: desktop ? 43 : 49,
        height: desktop ? 43 : 49,
        child: Icon(icon, color: const Color(0xFF795D50), size: desktop ? 23 : 25),
      ),
    ),
  );
}

class _DomePainter extends CustomPainter {
  _DomePainter({required this.phase});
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
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi * 1.13,
        math.pi * .74, false, outer);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius * .87), math.pi * 1.13,
        math.pi * .74, false, inner);

    final ticks = Paint()
      ..color = Colors.white.withOpacity(.64)
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    const count = 65;
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final angle = math.pi * 1.13 + math.pi * .74 * t;
      final pulse = (math.sin((t * math.pi * 2) + phase * math.pi * 2) + 1) * .5;
      final r1 = radius * (.925 + pulse * .006);
      final r2 = radius * (.965 + pulse * .006);
      final p1 = Offset(center.dx + math.cos(angle) * r1, center.dy + math.sin(angle) * r1);
      final p2 = Offset(center.dx + math.cos(angle) * r2, center.dy + math.sin(angle) * r2);
      canvas.drawLine(p1, p2, ticks);
    }
    final markerAngle = math.pi * 1.5;
    final marker = Offset(center.dx + math.cos(markerAngle) * radius * .87,
        center.dy + math.sin(markerAngle) * radius * .87);
    canvas.drawCircle(marker, 5.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _DomePainter oldDelegate) => oldDelegate.phase != phase;
}
