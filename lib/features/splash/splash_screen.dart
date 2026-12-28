import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';
import 'package:melodix/core/theme/melodix_logo.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _wordmarkFade;
  late final CurvedAnimation _glowCurve;
  late final Animation<double> _glow;
  bool _started = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MelodixMotion.splash,
    );

    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.32, curve: MelodixMotion.curve),
    );
    _logoScale = Tween<double>(begin: 0.92, end: 1).animate(_logoFade);
    _wordmarkFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.46, curve: MelodixMotion.curve),
    );
    _glowCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.78, curve: MelodixMotion.fadeCurve),
    );
    _glow = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.18, end: 0.42),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.42, end: 0.22),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.22, end: 0.0),
        weight: 30,
      ),
    ]).animate(_glowCurve);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _goNext();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (MelodixMotion.prefersReducedMotion(context)) {
      _controller.duration = MelodixMotion.reducedSplash;
      _controller.forward();
      return;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _disposeIfCurved(_logoFade);
    _disposeIfCurved(_wordmarkFade);
    _glowCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _disposeIfCurved(Animation<double> animation) {
    if (animation is CurvedAnimation) {
      animation.dispose();
    }
  }

  void _goNext() {
    if (_navigated || !mounted) {
      return;
    }
    _navigated = true;
    final loggedIn = ref.read(authControllerProvider) != null;
    context.go(loggedIn ? '/inicio' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: MelodixColors.accent.withValues(
                              alpha: _glow.value,
                            ),
                            blurRadius: 36,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: _wordmarkFade,
                  child: const Text(
                    'Melodix',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            );
          },
          child: const MelodixLogo(height: 120),
        ),
      ),
    );
  }
}
