import 'package:material_ui/material_ui.dart';

/// Shared timings and curves for Melodix UI motion.
/// Prefer short ease-out motion; skip or shorten it when the OS requests it.
abstract final class MelodixMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration tab = Duration(milliseconds: 450);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration entrance = Duration(milliseconds: 560);
  static const Duration splash = Duration(milliseconds: 1900);
  static const Duration reducedSplash = Duration(milliseconds: 180);

  static const Curve curve = Curves.easeOutCubic;
  static const Curve fadeCurve = Curves.easeOut;

  static const Offset pageSlide = Offset(0.04, 0);
  static const Offset entranceSlide = Offset(0, 0.035);
  static const Offset tabSlide = Offset(1, 0);
  static const double tabIconSelectedScale = 1.08;

  /// Android "Remove animations" and iOS Reduce Motion.
  static bool prefersReducedMotion(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return true;
    }
    return MediaQuery.maybeOf(context)?.reduceMotion ?? false;
  }

  static Duration durationOf(BuildContext context, Duration normal) {
    return prefersReducedMotion(context) ? Duration.zero : normal;
  }
}
