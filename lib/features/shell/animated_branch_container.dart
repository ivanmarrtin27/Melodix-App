import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';

/// Keeps branch navigators alive and cross-fades when the selected tab changes.
class AnimatedBranchContainer extends StatefulWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<AnimatedBranchContainer> createState() => _AnimatedBranchContainerState();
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
      duration: MelodixMotion.standard,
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
      ..duration = MelodixMotion.standard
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
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++) _buildBranch(i),
      ],
    );
  }

  Widget _buildBranch(int index) {
    final child = widget.children[index];
    final isCurrent = index == widget.currentIndex;
    final isOutgoing = index == _outgoingIndex;

    if (!isCurrent && !isOutgoing) {
      return Offstage(
        offstage: true,
        child: TickerMode(enabled: false, child: child),
      );
    }

    final incomingOffset = Offset(
      MelodixMotion.tabSlide.dx * _direction,
      0,
    );
    final outgoingOffset = Offset(
      -MelodixMotion.tabSlide.dx * _direction,
      0,
    );

    final opacity = isCurrent
        ? _curved
        : ReverseAnimation(_curved);
    final slide = isCurrent
        ? Tween<Offset>(begin: incomingOffset, end: Offset.zero).animate(_curved)
        : Tween<Offset>(begin: Offset.zero, end: outgoingOffset).animate(_curved);

    return IgnorePointer(
      ignoring: !isCurrent,
      child: TickerMode(
        enabled: isCurrent,
        child: FadeTransition(
          opacity: opacity,
          child: SlideTransition(position: slide, child: child),
        ),
      ),
    );
  }
}
