import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';

/// Mantiene vivos los navegadores de cada rama y transiciona al cambiar de pestaña.
class AnimatedBranchContainer extends StatefulWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;
  int? _outgoingIndex;
  double _direction = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MelodixMotion.tab,
      value: 1,
    );
    _curved = CurvedAnimation(parent: _controller, curve: MelodixMotion.curve);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _outgoingIndex != null) {
        setState(() => _outgoingIndex = null);
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) {
      return;
    }

    _direction = widget.currentIndex >= oldWidget.currentIndex ? 1 : -1;
    if (MelodixMotion.prefersReducedMotion(context)) {
      _outgoingIndex = null;
      _controller.value = 1;
      return;
    }

    _outgoingIndex = oldWidget.currentIndex;
    _controller
      ..duration = MelodixMotion.tab
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MelodixMotion.prefersReducedMotion(context);
    final branches = <Widget>[
      for (var i = 0; i < widget.children.length; i++)
        if (i != widget.currentIndex && i != _outgoingIndex)
          KeyedSubtree(
            key: ValueKey<int>(i),
            child: _buildBranch(i, reduceMotion: reduceMotion),
          ),
      if (_outgoingIndex != null)
        KeyedSubtree(
          key: ValueKey<int>(_outgoingIndex!),
          child: _buildBranch(_outgoingIndex!, reduceMotion: reduceMotion),
        ),
      KeyedSubtree(
        key: ValueKey<int>(widget.currentIndex),
        child: _buildBranch(widget.currentIndex, reduceMotion: reduceMotion),
      ),
    ];

    return ClipRect(
      child: Stack(fit: StackFit.expand, children: branches),
    );
  }

  Widget _buildBranch(int index, {required bool reduceMotion}) {
    final child = widget.children[index];
    final isCurrent = index == widget.currentIndex;
    final isOutgoing = index == _outgoingIndex;

    if (!isCurrent && !isOutgoing) {
      return Offstage(
        offstage: true,
        child: TickerMode(enabled: false, child: child),
      );
    }

    final opacity = isCurrent ? _curved : ReverseAnimation(_curved);

    if (reduceMotion) {
      return IgnorePointer(
        ignoring: !isCurrent,
        child: TickerMode(
          enabled: isCurrent,
          child: FadeTransition(opacity: opacity, child: child),
        ),
      );
    }

    final incomingOffset = Offset(MelodixMotion.tabSlide.dx * _direction, 0);
    final outgoingOffset = Offset(-MelodixMotion.tabSlide.dx * _direction, 0);

    final slide = isCurrent
        ? Tween<Offset>(
            begin: incomingOffset,
            end: Offset.zero,
          ).animate(_curved)
        : Tween<Offset>(
            begin: Offset.zero,
            end: outgoingOffset,
          ).animate(_curved);
    final fade = isCurrent
        ? Tween<double>(begin: 0.88, end: 1).animate(_curved)
        : Tween<double>(begin: 1, end: 0.88).animate(_curved);

    return IgnorePointer(
      ignoring: !isCurrent,
      child: TickerMode(
        enabled: isCurrent,
        child: FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        ),
      ),
    );
  }
}
