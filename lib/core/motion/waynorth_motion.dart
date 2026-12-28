import 'package:flutter/animation.dart';

/// Shared motion language for the WAY/NORTH desktop experience.
///
/// Keep motion quiet and purposeful: entrances establish hierarchy, interaction
/// feedback confirms intent, and ambient movement should never compete with
/// Scripture or editorial content.
abstract final class WayNorthMotion {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve settle = Cubic(0.18, 0.72, 0.24, 1.0);
  static const Curve press = Curves.easeOutQuart;

  static const Duration instant = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration interaction = Duration(milliseconds: 240);
  static const Duration surface = Duration(milliseconds: 420);
  static const Duration entrance = Duration(milliseconds: 620);
  static const Duration hero = Duration(milliseconds: 820);

  static const Duration stagger = Duration(milliseconds: 76);
  static const Duration ambientCycle = Duration(seconds: 22);

  static const double hoverLift = 2.0;
  static const double hoverScale = 1.006;
  static const double pressScale = .985;
}
