import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/motion/waynorth_motion.dart';

/// A one-shot, reduced-motion-aware entrance used by desktop regions.
/// Delay is intentionally supplied by the composition so the page reveals in
/// a deliberate rhythm instead of every child animating simultaneously.
class WayNorthDesktopReveal extends StatefulWidget {
  const WayNorthDesktopReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = WayNorthMotion.entrance,
    this.offset = const Offset(0, .018),
    this.beginScale = .992,
    this.curve = WayNorthMotion.emphasized,
    this.enabled = true,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double beginScale;
  final Curve curve;
  final bool enabled;

  @override
  State<WayNorthDesktopReveal> createState() => _WayNorthDesktopRevealState();
}

class _WayNorthDesktopRevealState extends State<WayNorthDesktopReveal>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;
  late Animation<double> _scale;
  bool _reducedMotion = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _configureAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startIfAllowed());
  }

  void _configureAnimations() {
    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _slide = Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(curved);
    _scale = Tween<double>(begin: widget.beginScale, end: 1).animate(curved);
  }

  void _startIfAllowed() {
    if (!mounted) return;
    if (!widget.enabled || _reducedMotion) {
      _controller.value = 1;
      return;
    }
    _delayTimer?.cancel();
    _delayTimer = Timer(widget.delay, () {
      if (mounted && !_reducedMotion &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.inactive &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.detached) {
        _controller.forward();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _delayTimer?.cancel();
      _controller.stop();
    } else if (widget.enabled && !_reducedMotion && !_controller.isCompleted) {
      _startIfAllowed();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduced != _reducedMotion) {
      _reducedMotion = reduced;
      if (_reducedMotion) _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant WayNorthDesktopReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
      _configureAnimations();
    }
    if (!oldWidget.enabled && widget.enabled) _startIfAllowed();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _reducedMotion) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(_slide.value.dx * 180, _slide.value.dy * 180),
            child: Transform.scale(
              scale: _scale.value,
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Desktop-only hover affordance. It changes only the visual treatment; it
/// never owns or intercepts the child's tap/keyboard behaviour.
class WayNorthDesktopHover extends StatefulWidget {
  const WayNorthDesktopHover({
    super.key,
    required this.child,
    this.enabled = true,
    this.lift = WayNorthMotion.hoverLift,
    this.scale = WayNorthMotion.hoverScale,
    this.duration = WayNorthMotion.interaction,
    this.cursor = SystemMouseCursors.basic,
  });

  final Widget child;
  final bool enabled;
  final double lift;
  final double scale;
  final Duration duration;
  final MouseCursor cursor;

  @override
  State<WayNorthDesktopHover> createState() => _WayNorthDesktopHoverState();
}

class _WayNorthDesktopHoverState extends State<WayNorthDesktopHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final active = widget.enabled && _hovered && !reduced;
    return MouseRegion(
      cursor: widget.enabled ? widget.cursor : SystemMouseCursors.basic,
      onEnter: widget.enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: widget.enabled ? (_) => setState(() => _hovered = false) : null,
      child: AnimatedSlide(
        duration: reduced ? Duration.zero : widget.duration,
        curve: WayNorthMotion.standard,
        offset: active ? Offset(0, -widget.lift / 240) : Offset.zero,
        child: AnimatedScale(
          duration: reduced ? Duration.zero : widget.duration,
          curve: WayNorthMotion.standard,
          scale: active ? widget.scale : 1,
          child: widget.child,
        ),
      ),
    );
  }
}

/// A low-contrast animated light field behind the existing desktop canvas.
/// It is deliberately subtle and ignores pointer input. The underlying canvas,
/// card colours and layout remain the visual source of truth.
class WayNorthDesktopAtmosphere extends StatefulWidget {
  const WayNorthDesktopAtmosphere({super.key, required this.child});
  final Widget child;

  @override
  State<WayNorthDesktopAtmosphere> createState() =>
      _WayNorthDesktopAtmosphereState();
}

class _WayNorthDesktopAtmosphereState extends State<WayNorthDesktopAtmosphere>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: WayNorthMotion.ambientCycle,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _syncAnimationState() {
    if (!mounted) return;
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final active = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (reduced || !active) {
      _controller.stop();
      _controller.value = .5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _syncAnimationState();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    painter: _DesktopAtmospherePainter(_controller.value),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}

class _DesktopAtmospherePainter extends CustomPainter {
  const _DesktopAtmospherePainter(this.phase);
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final wave = math.sin(phase * math.pi * 2);
    final drift = math.cos(phase * math.pi * 2);
    final paint = Paint()..blendMode = BlendMode.softLight;
    final first = Rect.fromCircle(
      center: Offset(size.width * (.76 + drift * .035), size.height * (.18 + wave * .035)),
      radius: size.width * .34,
    );
    paint.shader = RadialGradient(
      colors: [const Color(0xFFF5B5A7).withOpacity(.055), Colors.transparent],
    ).createShader(first);
    canvas.drawRect(Offset.zero & size, paint);

    final second = Rect.fromCircle(
      center: Offset(size.width * (.12 - drift * .025), size.height * (.78 - wave * .025)),
      radius: size.width * .28,
    );
    paint.shader = RadialGradient(
      colors: [const Color(0xFFE6D9CE).withOpacity(.045), Colors.transparent],
    ).createShader(second);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _DesktopAtmospherePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Adds a restrained pointer press response without replacing the child's
/// GestureDetector/InkWell or changing its semantics and hit testing.
class WayNorthDesktopPressFeedback extends StatefulWidget {
  const WayNorthDesktopPressFeedback({super.key, required this.child});
  final Widget child;

  @override
  State<WayNorthDesktopPressFeedback> createState() =>
      _WayNorthDesktopPressFeedbackState();
}

class _WayNorthDesktopPressFeedbackState
    extends State<WayNorthDesktopPressFeedback> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: reduced ? Duration.zero : WayNorthMotion.instant,
        curve: WayNorthMotion.press,
        scale: _pressed && !reduced ? WayNorthMotion.pressScale : 1,
        child: widget.child,
      ),
    );
  }
}
