import 'package:flutter/animation.dart';

/// Shared motion tokens. All durations use [Curves.easeOut] at call sites.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);

  static const Curve curve = Curves.easeOut;

  static Animation<double> tween({
    required AnimationController controller,
    double begin = 0,
    double end = 1,
  }) {
    return Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(parent: controller, curve: curve),
    );
  }
}
