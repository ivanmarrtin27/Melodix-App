import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/motion/melodix_motion.dart';

/// Página de autenticación: fundido con un ligero deslizamiento horizontal.
CustomTransitionPage<void> melodixAuthPage({
  required LocalKey key,
  required Widget child,
  Offset beginOffset = MelodixMotion.pageSlide,
}) {
  return CustomTransitionPage<void>(
    key: key,
    opaque: false,
    transitionDuration: MelodixMotion.page,
    reverseTransitionDuration: MelodixMotion.page,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MelodixMotion.prefersReducedMotion(context)) {
        return child;
      }
      return FadeSlideTransition(
        animation: animation,
        beginOffset: beginOffset,
        child: child,
      );
    },
  );
}

/// Shell / post-login: solo fundido, sin corte brusco desde el acceso.
CustomTransitionPage<void> melodixFadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    opaque: false,
    transitionDuration: MelodixMotion.page,
    reverseTransitionDuration: MelodixMotion.page,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MelodixMotion.prefersReducedMotion(context)) {
        return child;
      }
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: MelodixMotion.curve),
        child: child,
      );
    },
  );
}

NoTransitionPage<void> melodixInstantPage({
  required LocalKey key,
  required Widget child,
}) {
  return NoTransitionPage<void>(key: key, child: child);
}
