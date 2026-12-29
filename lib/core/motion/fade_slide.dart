import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';

/// Fundido + ligero deslizamiento dirigido por [animation]. Lo usan páginas y entradas.
class FadeSlideTransition extends StatelessWidget {
  const FadeSlideTransition({
    super.key,
    required this.animation,
    required this.child,
    this.beginOffset = MelodixMotion.entranceSlide,
  });

  final Animation<double> animation;
  final Widget child;
  final Offset beginOffset;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: animation, curve: MelodixMotion.curve);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Fundido/deslizamiento de un solo uso para un bloque de contenido (títulos de pestaña, cuerpo de perfil).
class ContentEntrance extends StatefulWidget {
  const ContentEntrance({super.key, required this.child});

  final Widget child;

  @override
  State<ContentEntrance> createState() => _ContentEntranceState();
}

class _ContentEntranceState extends State<ContentEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MelodixMotion.standard,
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeSlideTransition(animation: _controller, child: widget.child);
  }
}

/// Escalonar el fundido/deslizamiento de una columna de hijos en la primera aparición.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.children,
    this.delay = Duration.zero,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final Duration delay;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<Animation<double>> _itemAnimations;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MelodixMotion.entrance,
    );
    _itemAnimations = _buildItemAnimations();
  }

  @override
  void didUpdateWidget(covariant StaggeredEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _disposeItemAnimations();
      _itemAnimations = _buildItemAnimations();
    }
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
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _disposeItemAnimations();
    _controller.dispose();
    super.dispose();
  }

  List<Animation<double>> _buildItemAnimations() {
    final count = widget.children.length;
    if (count == 0) {
      return const <Animation<double>>[];
    }
    return List<Animation<double>>.generate(count, (index) {
      final start = (index / (count + 1)).clamp(0.0, 0.72);
      final end = (start + 0.42).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: MelodixMotion.curve),
      );
    });
  }

  void _disposeItemAnimations() {
    for (final animation in _itemAnimations) {
      if (animation is CurvedAnimation) {
        animation.dispose();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          FadeSlideTransition(
            animation: i < _itemAnimations.length
                ? _itemAnimations[i]
                : _controller,
            child: widget.children[i],
          ),
      ],
    );
  }
}

/// Funde y desliza el error de formulario en lugar de mostrarlo de golpe.
class AnimatedFormError extends StatelessWidget {
  const AnimatedFormError({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final duration = MelodixMotion.durationOf(context, MelodixMotion.fast);
    return AnimatedSize(
      duration: duration,
      curve: MelodixMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: MelodixMotion.curve,
        switchOutCurve: MelodixMotion.fadeCurve,
        transitionBuilder: (child, animation) {
          return FadeSlideTransition(
            animation: animation,
            beginOffset: const Offset(0, -0.12),
            child: child,
          );
        },
        child: message == null
            ? const SizedBox(width: double.infinity)
            : Padding(
                key: ValueKey<String>(message!),
                padding: const EdgeInsets.only(top: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    message!,
                    style: const TextStyle(color: Color(0xFFFF8A80)),
                  ),
                ),
              ),
      ),
    );
  }
}
