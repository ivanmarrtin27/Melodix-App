import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: navigationShell,
      bottomNavigationBar: _MelodixTabBar(
        currentIndex: navigationShell.currentIndex,
        onSelect: _goBranch,
      ),
    );
  }
}

class _MelodixTabBar extends StatelessWidget {
  const _MelodixTabBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const _items = <_TabSpec>[
    _TabSpec(
      label: 'Inicio',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _TabSpec(label: 'Buscar', icon: Icons.search, selectedIcon: Icons.search),
    _TabSpec(
      label: 'Biblioteca',
      icon: Icons.library_music_outlined,
      selectedIcon: Icons.library_music,
    ),
    _TabSpec(
      label: 'Perfil',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: MelodixColors.tabBar,
        border: Border(
          top: BorderSide(color: MelodixColors.hairline, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / _items.length;
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        Expanded(
                          child: _TabButton(
                            spec: _items[i],
                            selected: i == currentIndex,
                            onTap: () => onSelect(i),
                          ),
                        ),
                    ],
                  ),
                  _SlidingTabIndicator(
                    currentIndex: currentIndex,
                    tabWidth: tabWidth,
                    tabCount: _items.length,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _SlidingTabIndicator extends StatelessWidget {
  const _SlidingTabIndicator({
    required this.currentIndex,
    required this.tabWidth,
    required this.tabCount,
  });

  final int currentIndex;
  final double tabWidth;
  final int tabCount;

  static const double _width = 18;
  static const double _height = 3;

  @override
  Widget build(BuildContext context) {
    final duration = MelodixMotion.durationOf(context, MelodixMotion.tab);
    final left = (tabWidth * currentIndex) + ((tabWidth - _width) / 2);

    return AnimatedPositioned(
      duration: duration,
      curve: MelodixMotion.curve,
      left: left.clamp(0, (tabWidth * tabCount) - _width),
      bottom: 1,
      child: IgnorePointer(
        child: Container(
          width: _width,
          height: _height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: const LinearGradient(
              colors: [MelodixColors.accentBright, MelodixColors.accentMid],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x663DFF8A), blurRadius: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatefulWidget {
  const _TabButton({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _select;
  late final CurvedAnimation _selectCurved;
  late final Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();
    _select = AnimationController(
      vsync: this,
      duration: MelodixMotion.tab,
      value: widget.selected ? 1 : 0,
    );
    _selectCurved = CurvedAnimation(
      parent: _select,
      curve: MelodixMotion.curve,
    );
    _iconScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.12), weight: 42),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.12,
          end: MelodixMotion.tabIconSelectedScale,
        ),
        weight: 58,
      ),
    ]).animate(_selectCurved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MelodixMotion.prefersReducedMotion(context)) {
      _select.value = widget.selected ? 1 : 0;
    }
  }

  @override
  void didUpdateWidget(covariant _TabButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) {
      return;
    }
    if (MelodixMotion.prefersReducedMotion(context)) {
      _select.value = widget.selected ? 1 : 0;
      return;
    }
    if (widget.selected) {
      _select.forward(from: 0);
    } else {
      _select.reverse();
    }
  }

  @override
  void dispose() {
    _selectCurved.dispose();
    _select.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
        child: AnimatedBuilder(
          animation: _select,
          builder: (context, _) {
            final t = _select.value;
            final color = Color.lerp(
              MelodixColors.tabMuted,
              MelodixColors.accent,
              t,
            )!;
            final scale = _select.status == AnimationStatus.reverse
                ? 1 + ((MelodixMotion.tabIconSelectedScale - 1) * t)
                : _iconScale.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: scale,
                  child: Icon(
                    t > 0.5 ? widget.spec.selectedIcon : widget.spec.icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.spec.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.lerp(
                      FontWeight.w400,
                      FontWeight.w600,
                      t,
                    ),
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
