import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared fade + scale for shell tab switches and fullscreen route pushes.
abstract final class AppPageTransitions {
  static const Duration duration = Duration(milliseconds: 220);
  static const Curve curve = Curves.easeOutQuad;
  static const double scaleBegin = 0.9;

  static Widget build({
    required Animation<double> animation,
    required Widget child,
  }) {
    final curved = CurvedAnimation(parent: animation, curve: curve);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: scaleBegin, end: 1).animate(curved),
        child: child,
      ),
    );
  }
}

/// [CustomTransitionPage] matching shell [TabSwitchTransition] motion.
class AppFadeScalePage<T> extends CustomTransitionPage<T> {
  AppFadeScalePage({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
          transitionDuration: AppPageTransitions.duration,
          reverseTransitionDuration: AppPageTransitions.duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return AppPageTransitions.build(
              animation: animation,
              child: child,
            );
          },
        );
}
