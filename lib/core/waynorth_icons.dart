import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Shared icon sizing tokens. Existing hit targets and component geometry stay owned by their widgets.
abstract final class WayNorthIconTokens {
  static const double metadata = 13;
  static const double compact = 16;
  static const double standard = 18;
  static const double action = 21;
  static const double feature = 28;
}

/// Central Phosphor vocabulary for every WAY/NORTH production surface.
/// Regular is the default. Fill is reserved for selected or toggled-on states.
abstract final class WayNorthIcons {
  static const IconData arrowLeft = PhosphorIconsRegular.arrowLeft;
  static const IconData arrowRight = PhosphorIconsRegular.arrowRight;
  static const IconData arrowUpRight = PhosphorIconsRegular.arrowUpRight;
  static const IconData arrowsClockwise = PhosphorIconsRegular.arrowsClockwise;
  static const IconData arrowsLeftRight = PhosphorIconsRegular.arrowsLeftRight;
  static const IconData arrowsOut = PhosphorIconsRegular.arrowsOut;
  static const IconData bellRinging = PhosphorIconsRegular.bellRinging;
  static const IconData bookOpen = PhosphorIconsRegular.bookOpen;
  static const IconData bookmarkSimple = PhosphorIconsRegular.bookmarkSimple;
  static const IconData bookmarks = PhosphorIconsRegular.bookmarks;
  static const IconData bookOpenText = PhosphorIconsRegular.bookOpenText;
  static const IconData calendarBlank = PhosphorIconsRegular.calendarBlank;
  static const IconData calendarCheck = PhosphorIconsRegular.calendarCheck;
  static const IconData caretLeft = PhosphorIconsRegular.caretLeft;
  static const IconData caretRight = PhosphorIconsRegular.caretRight;
  static const IconData chartLine = PhosphorIconsRegular.chartLine;
  static const IconData chartLineUp = PhosphorIconsRegular.chartLineUp;
  static const IconData checkCircle = PhosphorIconsRegular.checkCircle;
  static const IconData circle = PhosphorIconsRegular.circle;
  static const IconData clockCounterClockwise = PhosphorIconsRegular.clockCounterClockwise;
  static const IconData cloud = PhosphorIconsRegular.cloud;
  static const IconData cloudLightning = PhosphorIconsRegular.cloudLightning;
  static const IconData cloudRain = PhosphorIconsRegular.cloudRain;
  static const IconData compass = PhosphorIconsRegular.compass;
  static const IconData dotsThree = PhosphorIconsRegular.dotsThree;
  static const IconData filmStrip = PhosphorIconsRegular.filmStrip;
  static const IconData fire = PhosphorIconsRegular.fire;
  static const IconData flag = PhosphorIconsRegular.flag;
  static const IconData globe = PhosphorIconsRegular.globe;
  static const IconData heart = PhosphorIconsRegular.heart;
  static const IconData hourglassHigh = PhosphorIconsRegular.hourglassHigh;
  static const IconData house = PhosphorIconsRegular.house;
  static const IconData info = PhosphorIconsRegular.info;
  static const IconData lightbulb = PhosphorIconsRegular.lightbulb;
  static const IconData lightning = PhosphorIconsRegular.lightning;
  static const IconData lockKey = PhosphorIconsRegular.lockKey;
  static const IconData magnifyingGlass = PhosphorIconsRegular.magnifyingGlass;
  static const IconData magnifyingGlassPlus = PhosphorIconsRegular.magnifyingGlassPlus;
  static const IconData mapPin = PhosphorIconsRegular.mapPin;
  static const IconData palette = PhosphorIconsRegular.palette;
  static const IconData plant = PhosphorIconsRegular.plant;
  static const IconData play = PhosphorIconsRegular.play;
  static const IconData shield = PhosphorIconsRegular.shield;
  static const IconData shuffle = PhosphorIconsRegular.shuffle;
  static const IconData slidersHorizontal = PhosphorIconsRegular.slidersHorizontal;
  static const IconData snowflake = PhosphorIconsRegular.snowflake;
  static const IconData sparkle = PhosphorIconsRegular.sparkle;
  static const IconData sun = PhosphorIconsRegular.sun;
  static const IconData timer = PhosphorIconsRegular.timer;
  static const IconData user = PhosphorIconsRegular.user;
  static const IconData userCircle = PhosphorIconsRegular.userCircle;
  static const IconData userFocus = PhosphorIconsRegular.userFocus;
  static const IconData users = PhosphorIconsRegular.users;
  static const IconData usersThree = PhosphorIconsRegular.usersThree;
  static const IconData waveform = PhosphorIconsRegular.waveform;
  static const IconData x = PhosphorIconsRegular.x;
  static const IconData bookOpenTextDuotone = PhosphorIconsDuotone.bookOpenText;
  static const IconData heartFill = PhosphorIconsFill.heart;
  static const IconData userCircleFill = PhosphorIconsFill.userCircle;
  static const IconData userFill = PhosphorIconsFill.user;
  static const IconData calendarBlankFill = PhosphorIconsFill.calendarBlank;
  static const IconData usersThreeFill = PhosphorIconsFill.usersThree;
  static const IconData bookOpenTextFill = PhosphorIconsFill.bookOpenText;
  static const IconData bookmarkSimpleFill = PhosphorIconsFill.bookmarkSimple;
  static const IconData houseFill = PhosphorIconsFill.house;
  static const IconData compassFill = PhosphorIconsFill.compass;
  static const IconData bookOpenFill = PhosphorIconsFill.bookOpen;

  /// Returns a matching filled glyph for selected navigation/state icons.
  /// Unmapped icons intentionally remain Regular rather than changing weight arbitrarily.
  static IconData selected(IconData regular) {
    if (regular == heart) return heartFill;
    if (regular == bookmarkSimple) return bookmarkSimpleFill;
    if (regular == house) return houseFill;
    if (regular == compass) return compassFill;
    if (regular == bookOpen) return bookOpenFill;
    if (regular == bookOpenText) return bookOpenTextFill;
    if (regular == user) return userFill;
    if (regular == userCircle) return userCircleFill;
    if (regular == calendarBlank) return calendarBlankFill;
    if (regular == usersThree) return usersThreeFill;
    return regular;
  }
}

/// Small wrapper for consistent icon sizing and accessibility semantics.
class WayNorthIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  const WayNorthIcon(this.icon, {super.key, this.size, this.color, this.semanticLabel});
  @override
  Widget build(BuildContext context) => Icon(icon, size: size ?? WayNorthIconTokens.standard, color: color, semanticLabel: semanticLabel);
}

/// Restrained state transition for icons whose shape communicates a real state change.
class WayNorthAnimatedIcon extends StatelessWidget {
  final IconData icon;
  final Object stateKey;
  final double size;
  final Color? color;
  final String? semanticLabel;
  final bool reducedMotion;
  const WayNorthAnimatedIcon({super.key, required this.icon, required this.stateKey, required this.size, this.color, this.semanticLabel, this.reducedMotion = false});
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 180),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: ScaleTransition(scale: Tween<double>(begin: .82, end: 1).animate(animation), child: child)),
    child: Icon(icon, key: ValueKey<Object>(stateKey), size: size, color: color, semanticLabel: semanticLabel),
  );
}

/// Duotone is reserved for selective editorial emphasis, never used as the default.
class WayNorthDuotoneIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;
  final Color? secondaryColor;
  final double secondaryOpacity;
  final String? semanticLabel;
  const WayNorthDuotoneIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.secondaryColor,
    this.secondaryOpacity = .20,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) => PhosphorIcon(
    icon,
    size: size ?? WayNorthIconTokens.standard,
    color: color,
    semanticLabel: semanticLabel,
    duotoneSecondaryColor: secondaryColor,
    duotoneSecondaryOpacity: secondaryOpacity,
  );
}
