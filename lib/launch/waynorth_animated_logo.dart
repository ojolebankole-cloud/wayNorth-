import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Draws the official transparent_logo.svg artwork and choreographs its four
/// existing mark regions. The supplied SVG is an SVG wrapper around one
/// embedded transparent PNG (not four vector paths), so the artwork is decoded
/// from that embedded payload and revealed through precise component masks.
class WayNorthAnimatedLogo extends StatefulWidget {
  const WayNorthAnimatedLogo({super.key, this.width = 220, this.height = 220, this.animate = true});

  final double width;
  final double height;
  /// When false, renders the same supplied artwork fully assembled without
  /// starting a second entrance or resting animation (used inside the card).
  final bool animate;

  @override
  State<WayNorthAnimatedLogo> createState() => _WayNorthAnimatedLogoState();
}

class _WayNorthAnimatedLogoState extends State<WayNorthAnimatedLogo>
    with TickerProviderStateMixin {
  ui.Image? _artwork;
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2700),
  );
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _loadArtwork();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduced == _reducedMotion) return;
    _reducedMotion = reduced;
    if (!widget.animate || reduced) {
      _entrance.stop();
      _entrance.value = 1;
      _float.stop();
      _float.value = .5;
    } else if (widget.animate && _artwork != null && !_entrance.isCompleted) {
      _entrance.forward();
    } else if (widget.animate && _artwork != null) {
      _float.repeat(reverse: true);
    }
  }

  Future<void> _loadArtwork() async {
    try {
      final svg = await rootBundle.loadString('assets/brand/transparent_logo.svg');
      final match = RegExp(r'data:image/png;base64,([^"\s]+)').firstMatch(svg);
      if (match == null) throw const FormatException('SVG has no embedded PNG artwork.');
      final bytes = base64Decode(match.group(1)!);
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _artwork = frame.image);
      if (!widget.animate || _reducedMotion) {
        _entrance.value = 1;
      } else {
        _entrance.forward();
      }
      _entrance.addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted && widget.animate && !_reducedMotion) {
          _float.repeat(reverse: true);
        }
      });
    } catch (_) {
      // A missing/corrupt asset must not crash the launch surface.
      if (mounted) setState(() => _artwork = null);
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _float.dispose();
    _artwork?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: Listenable.merge([_entrance, _float]),
          builder: (context, _) {
            final progress = (!widget.animate || _reducedMotion) ? 1.0 : _entrance.value;
            final pullback = Curves.easeInOutCubic.transform(
              ((progress - .68) / .32).clamp(0.0, 1.0).toDouble(),
            );
            final scale = ui.lerpDouble(1.0, .70, pullback)!;
            final lift = ui.lerpDouble(0, -widget.height * .16, pullback)!;
            final drift = (!widget.animate || _reducedMotion) ? 0.0 : (1 - _float.value) * 2.5;
            return Transform.translate(
              offset: Offset(0, lift + drift),
              child: Transform.scale(
                scale: scale,
                child: CustomPaint(
                  painter: _LogoAssemblyPainter(
                    artwork: _artwork,
                    progress: progress,
                    reducedMotion: _reducedMotion,
                  ),
                  size: Size(widget.width, widget.height),
                ),
              ),
            );
          },
        ),
      );
}

class _LogoAssemblyPainter extends CustomPainter {
  const _LogoAssemblyPainter({
    required this.artwork,
    required this.progress,
    required this.reducedMotion,
  });

  final ui.Image? artwork;
  final double progress;
  final bool reducedMotion;

  // Coordinates are in the supplied 1536 × 1536 transparent SVG viewBox.
  // Order: first stroke, third component (arrow), second stroke, fourth tip.
  static const _components = <List<Offset>>[
    [
      Offset(0, 522), Offset(314, 522), Offset(417, 680),
      Offset(628, 1012), Offset(616, 1031), Offset(472, 1257),
      Offset(462, 1248), Offset(356, 1080), Offset(353, 1080),
      Offset(354, 1077), Offset(168, 786), Offset(162, 781),
      Offset(163, 778), Offset(107, 695), Offset(108, 692),
      Offset(6, 533), Offset(1, 528), Offset(0, 531),
    ],
    [
      Offset(1040, 277), Offset(934, 464), Offset(1040, 418),
      Offset(1142, 465), Offset(1145, 464),
    ],
    [
      Offset(748, 277), Offset(753, 280), Offset(882, 485),
      Offset(886, 487), Offset(899, 512), Offset(1219, 1011),
      Offset(1177, 1081), Offset(1062, 1257), Offset(1033, 1216),
      Offset(590, 522),
    ],
    [
      Offset(1183, 522), Offset(1535, 524), Offset(1422, 704),
      Offset(1419, 704), Offset(1369, 784), Offset(1358, 796),
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final image = artwork;
    if (image == null) return;
    final sx = size.width / 1536;
    final sy = size.height / 1536;
    canvas.save();
    canvas.scale(sx, sy);
    final source = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final paint = Paint()..filterQuality = FilterQuality.high;
    final order = const [0, 2, 1, 3];
    for (var step = 0; step < order.length; step++) {
      final start = step * .17;
      final end = (step + 1) * .17;
      final reveal = reducedMotion ? 1.0 : ((progress - start) / (end - start)).clamp(0.0, 1.0).toDouble();
      if (reveal <= 0) continue;
      final points = _components[order[step]];
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      path.close();
      canvas.save();
      canvas.clipPath(path);
      // A short directional reveal keeps each piece composed, rather than
      // introducing bounce, rotation, glow or an extra decorative effect.
      if (reveal < 1) {
        final bounds = path.getBounds();
        canvas.clipRect(Rect.fromLTWH(bounds.left, bounds.top, bounds.width * reveal, bounds.height));
      }
      canvas.drawImageRect(image, source, source, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoAssemblyPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.progress != progress ||
      oldDelegate.reducedMotion != reducedMotion;
}
