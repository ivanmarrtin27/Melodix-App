import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';
import 'package:melodix/core/theme/melodix_logo.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_controller.dart';

const double _splashLogoHeight = 124;

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _widthCurve;
  late final CurvedAnimation _heightCurve;
  late final CurvedAnimation _leftNoteCurve;
  late final CurvedAnimation _rightNoteCurve;
  late final CurvedAnimation _scaleCurve;
  late final CurvedAnimation _glowCurve;
  late final Animation<double> _height;
  late final Animation<double> _scale;
  late final Animation<double> _glow;
  bool _started = false;
  bool _navigated = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MelodixMotion.splash,
    );

    // La cinta de la M se dibuja de izquierda a derecha y luego se asientan las cabezas de las notas.
    _widthCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.58, curve: MelodixMotion.curve),
    );
    _heightCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.74, curve: MelodixMotion.curve),
    );
    _height = Tween<double>(begin: 0.50, end: 1).animate(_heightCurve);
    _leftNoteCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.62, curve: MelodixMotion.curve),
    );
    _rightNoteCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.40, 0.76, curve: MelodixMotion.curve),
    );
    _scaleCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.72, 1.0, curve: MelodixMotion.curve),
    );
    _scale = Tween<double>(begin: 1.045, end: 1).animate(_scaleCurve);
    _glowCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 1.0, curve: MelodixMotion.fadeCurve),
    );
    _glow = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 0.40),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.40, end: 0.16),
        weight: 55,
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
    _reduceMotion = MelodixMotion.prefersReducedMotion(context);
    if (_reduceMotion) {
      _controller.duration = MelodixMotion.reducedSplash;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _widthCurve.dispose();
    _heightCurve.dispose();
    _leftNoteCurve.dispose();
    _rightNoteCurve.dispose();
    _scaleCurve.dispose();
    _glowCurve.dispose();
    _controller.dispose();
    super.dispose();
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
            if (_reduceMotion) {
              return child!;
            }
            return _LogoReveal(
              widthProgress: _widthCurve.value,
              heightProgress: _height.value,
              leftNoteProgress: _leftNoteCurve.value,
              rightNoteProgress: _rightNoteCurve.value,
              scale: _scale.value,
              glow: _glow.value,
            );
          },
          child: const MelodixLogo(height: _splashLogoHeight),
        ),
      ),
    );
  }
}

/// Construye la nota-M por partes: primero la cinta y luego cada cabeza de nota.
class _LogoReveal extends StatelessWidget {
  const _LogoReveal({
    required this.widthProgress,
    required this.heightProgress,
    required this.leftNoteProgress,
    required this.rightNoteProgress,
    required this.scale,
    required this.glow,
  });

  final double widthProgress;
  final double heightProgress;
  final double leftNoteProgress;
  final double rightNoteProgress;
  final double scale;
  final double glow;

  @override
  Widget build(BuildContext context) {
    const logo = MelodixLogo(height: _splashLogoHeight);
    final wipe = widthProgress.clamp(0.0, 1.0);
    final softEdge = (wipe + 0.16).clamp(0.0, 1.0);

    return Transform.scale(
      scale: scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: MelodixColors.accent.withValues(alpha: glow),
              blurRadius: 36,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            _NoteHead(
              progress: leftNoteProgress,
              slide: const Offset(-10, 14),
              clipper: const _RegionClipper(
                left: 0,
                top: 0.52,
                right: 0.46,
                bottom: 1,
              ),
            ),
            _NoteHead(
              progress: rightNoteProgress,
              slide: const Offset(10, 14),
              clipper: const _RegionClipper(
                left: 0.54,
                top: 0.50,
                right: 1,
                bottom: 1,
              ),
            ),
            ClipRect(
              clipper: _ConstructionClipper(
                widthProgress: wipe,
                heightProgress: heightProgress,
              ),
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: const [
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0, wipe, softEdge < wipe ? 1.0 : softEdge],
                  ).createShader(bounds);
                },
                child: logo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteHead extends StatelessWidget {
  const _NoteHead({
    required this.progress,
    required this.slide,
    required this.clipper,
  });

  final double progress;
  final Offset slide;
  final CustomClipper<Rect> clipper;

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: slide * (1 - t),
        child: ClipRect(
          clipper: clipper,
          child: const MelodixLogo(height: _splashLogoHeight),
        ),
      ),
    );
  }
}

class _ConstructionClipper extends CustomClipper<Rect> {
  const _ConstructionClipper({
    required this.widthProgress,
    required this.heightProgress,
  });

  final double widthProgress;
  final double heightProgress;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(
      0,
      0,
      size.width * widthProgress.clamp(0.0, 1.0),
      size.height * heightProgress.clamp(0.0, 1.0),
    );
  }

  @override
  bool shouldReclip(covariant _ConstructionClipper oldClipper) {
    return oldClipper.widthProgress != widthProgress ||
        oldClipper.heightProgress != heightProgress;
  }
}

class _RegionClipper extends CustomClipper<Rect> {
  const _RegionClipper({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(
      size.width * left,
      size.height * top,
      size.width * right,
      size.height * bottom,
    );
  }

  @override
  bool shouldReclip(covariant _RegionClipper oldClipper) {
    return oldClipper.left != left ||
        oldClipper.top != top ||
        oldClipper.right != right ||
        oldClipper.bottom != bottom;
  }
}
