import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/motion/melodix_motion.dart';
import 'package:melodix/core/theme/melodix_logo.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_animated_background.dart';

class AuthScaffold extends StatefulWidget {
  const AuthScaffold({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logo;
  late final Animation<double> _wordmark;
  late final Animation<double> _title;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MelodixMotion.entrance,
    );
    _logo = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.42, curve: MelodixMotion.curve),
    );
    _wordmark = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.55, curve: MelodixMotion.curve),
    );
    _title = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.68, curve: MelodixMotion.curve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (MelodixMotion.prefersReducedMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _disposeIfCurved(_logo);
    _disposeIfCurved(_wordmark);
    _disposeIfCurved(_title);
    _controller.dispose();
    super.dispose();
  }

  void _disposeIfCurved(Animation<double> animation) {
    if (animation is CurvedAnimation) {
      animation.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthAnimatedBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: MelodixColors.glass,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: MelodixColors.accent.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FadeSlideTransition(
                            animation: _logo,
                            child: const MelodixLogo(height: 72),
                          ),
                          const SizedBox(height: 12),
                          FadeSlideTransition(
                            animation: _wordmark,
                            child: const Text(
                              'Melodix',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeSlideTransition(
                            animation: _title,
                            child: Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: MelodixColors.muted,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          widget.child,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
