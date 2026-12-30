import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../onboarding/waynorth_onboarding_welcome_screen.dart';
import '../welcome/waynorth_welcome_screen.dart';

/// A short, white, brand-only opening. The existing welcome experience remains
/// the next route; this screen does not replace or alter that experience.
class WayNorthLogoSplash extends StatefulWidget {
  const WayNorthLogoSplash({super.key, required this.dashboardBuilder});

  final WidgetBuilder dashboardBuilder;

  @override
  State<WayNorthLogoSplash> createState() => _WayNorthLogoSplashState();
}

class _WayNorthLogoSplashState extends State<WayNorthLogoSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _advanceTimer;
  bool _hasAdvanced = false;

  static const _pieces = <String>[
    'assets/brand/animated_mark/part_1.png',
    'assets/brand/animated_mark/part_3.png',
    'assets/brand/animated_mark/part_2.png',
    'assets/brand/animated_mark/part_4.png',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..forward();
    _advanceTimer = Timer(const Duration(milliseconds: 4100), _openNextScreen);
  }

  Future<void> _openNextScreen() async {
    if (!mounted || _hasAdvanced) return;
    _hasAdvanced = true;
    var hasCompletedIntroduction = false;
    try {
      final preferences = await SharedPreferences.getInstance();
      hasCompletedIntroduction = preferences.getBool(
            'waynorth_onboarding_welcome_completed_v1',
          ) ??
          false;
    } catch (_) {
      // Treat unavailable preferences as a first launch rather than failing.
    }
    if (!mounted) return;
    final Widget nextScreen = hasCompletedIntroduction
        ? WayNorthWelcomeScreen(dashboardBuilder: widget.dashboardBuilder)
        : WayNorthOnboardingWelcomeScreen(
            nextScreenBuilder: (_) => WayNorthWelcomeScreen(
              dashboardBuilder: widget.dashboardBuilder,
            ),
          );
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      _advanceTimer?.cancel();
      _advanceTimer = Timer(const Duration(milliseconds: 450), _openNextScreen);
    }
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth * .76;
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  final sweep = Curves.easeInOut.transform(
                    ((t - .89) / .11).clamp(0.0, 1.0),
                  );
                  return SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (var i = 0; i < _pieces.length; i++)
                          _buildPiece(i, t),
                        if (t >= .89)
                          _buildLightSweep(sweep),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPiece(int index, double progress) {
    // Each component arrives in the agreed order: 1, 3 (arrow), 2, 4.
    const starts = <double>[0.00, .19, .39, .59];
    const ends = <double>[.31, .50, .70, .88];
    final local = ((progress - starts[index]) /
            (ends[index] - starts[index]))
        .clamp(0.0, 1.0);
    final eased = Curves.easeOutCubic.transform(local);
    final offsets = <Offset>[
      const Offset(-.30, 0),
      const Offset(0, -.28),
      const Offset(0, .25),
      const Offset(.30, 0),
    ];
    final offset = Offset.lerp(offsets[index], Offset.zero, eased)!;
    final opacity = Curves.easeIn.transform(local);
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(offset.dx * 300, offset.dy * 300),
        child: Image.asset(_pieces[index], fit: BoxFit.contain),
      ),
    );
  }

  Widget _buildLightSweep(double progress) {
    return IgnorePointer(
      child: ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          final x = -1.2 + progress * 2.4;
          return LinearGradient(
            begin: Alignment(x - .28, -1),
            end: Alignment(x + .28, 1),
            colors: const [
              Colors.transparent,
              Color(0x00FFFFFF),
              Color(0xBFFFFFFF),
              Color(0x00FFFFFF),
              Colors.transparent,
            ],
            stops: const [0, .36, .50, .64, 1],
          ).createShader(bounds);
        },
        child: Image.asset(
          'assets/brand/waynorth_logo.png',
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

