import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Shared desktop route and overlay transitions for WAY/NORTH.
/// Mobile routes intentionally keep their existing Material behaviour.
abstract final class WayNorthDesktopTransitions {
  static const Duration dialogDuration = Duration(milliseconds: 360);
  static const Duration pageDuration = Duration(milliseconds: 440);

  static Future<T?> showExperienceDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String barrierLabel = 'Dismiss',
    Color barrierColor = const Color(0x66151515),
    bool barrierDismissible = true,
  }) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 850;
    if (!isDesktop) {
      return showDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: builder,
      );
    }

    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor,
      transitionDuration: MediaQuery.maybeOf(context)?.disableAnimations == true
          ? const Duration(milliseconds: 1)
          : dialogDuration,
      pageBuilder: (routeContext, animation, secondaryAnimation) =>
          builder(routeContext),
      transitionBuilder: (routeContext, animation, secondaryAnimation, child) {
        final reduced = MediaQuery.maybeOf(routeContext)?.disableAnimations ?? false;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final animatedSurface = reduced
            ? child
            : SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .018),
                  end: Offset.zero,
                ).animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(begin: .975, end: 1).animate(curved),
                  child: child,
                ),
              );
        // A shared desktop overlay treatment: dialogs sit over a softly
        // defocused application surface. Mobile keeps its existing Material route.
        return FadeTransition(
          opacity: curved,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: reduced ? 0 : 9 * animation.value,
              sigmaY: reduced ? 0 : 9 * animation.value,
            ),
            child: animatedSurface,
          ),
        );
      },
    );
  }

  static Route<T> page<T>(
    WidgetBuilder builder, {
    String? settingsName,
    bool reducedMotion = false,
  }) => PageRouteBuilder<T>(
        settings: RouteSettings(name: settingsName),
        opaque: true,
        transitionDuration: reducedMotion ? const Duration(milliseconds: 1) : pageDuration,
        reverseTransitionDuration: reducedMotion
            ? const Duration(milliseconds: 1)
            : const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) => builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          if (reduced) return FadeTransition(opacity: curved, child: child);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(.035, 0),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: .985, end: 1).animate(curved),
                child: child,
              ),
            ),
          );
        },
      );

  static Widget workspaceContent({
    required String keyValue,
    required Widget child,
    bool reducedMotion = false,
  }) => AnimatedSwitcher(
        duration: reducedMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 300),
        reverseDuration: reducedMotion ? const Duration(milliseconds: 1) : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (content, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(.012, .006),
              end: Offset.zero,
            ).animate(animation),
            child: content,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(keyValue), child: child),
      );
}
