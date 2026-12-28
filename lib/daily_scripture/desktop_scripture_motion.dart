import 'package:flutter/material.dart';

/// Small, reusable motion primitives for the desktop Daily Scripture edition.
/// They deliberately become static below the desktop breakpoint or when the
/// operating system requests reduced motion.
abstract final class DesktopScriptureMotion {
  static const Duration reveal = Duration(milliseconds: 720);
  static const Duration reference = Duration(milliseconds: 560);
  static const Curve curve = Cubic(0.2, 0.78, 0.2, 1);

  static Offset offsetFor(String motion) => switch (motion) {
        'line-rise' || 'staggered-words' => const Offset(0, .075),
        'vertical-reveal' => const Offset(0, .11),
        'directional-mask' || 'cover-slide' => const Offset(.055, 0),
        'split-reveal' => const Offset(-.035, .025),
        'page-unfold' => const Offset(0, .035),
        'dropcap-expand' || 'letterform-reveal' => const Offset(0, .045),
        'depth-parallax' => const Offset(0, .025),
        _ => const Offset(0, .018),
      };

  static Duration durationFor(String motion) => switch (motion) {
        'slow-drift-fade' || 'depth-parallax' => const Duration(milliseconds: 1050),
        'line-rise' || 'staggered-words' || 'vertical-reveal' => const Duration(milliseconds: 820),
        'dropcap-expand' || 'letterform-reveal' => const Duration(milliseconds: 900),
        'directional-mask' || 'split-reveal' || 'cover-slide' => const Duration(milliseconds: 760),
        _ => reveal,
      };
}

class DesktopScriptureReveal extends StatelessWidget {
  const DesktopScriptureReveal({
    super.key,
    required this.child,
    required this.motion,
    this.scale = false,
  });

  final Widget child;
  final String motion;
  final bool scale;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final enabled = (media?.size.width ?? 0) >= 850 &&
        (media?.disableAnimations ?? false) == false && motion != 'none';
    if (!enabled) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: DesktopScriptureMotion.durationFor(motion),
      curve: DesktopScriptureMotion.curve,
      child: child,
      builder: (context, value, content) {
        final offset = DesktopScriptureMotion.offsetFor(motion);
        return Opacity(
          opacity: value.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(offset.dx * 34 * (1 - value), offset.dy * 34 * (1 - value)),
            child: Transform.scale(
              scale: scale ? .975 + (.025 * value) : 1,
              child: content,
            ),
          ),
        );
      },
    );
  }
}
