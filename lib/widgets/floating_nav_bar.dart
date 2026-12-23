import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItem> _items = <_NavItem>[
    _NavItem(
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
      label: 'Main',
    ),
    _NavItem(
      activeIcon: Icons.pie_chart_rounded,
      inactiveIcon: Icons.pie_chart_outline_rounded,
      label: 'Statistics',
    ),
    _NavItem(
      activeIcon: Icons.calendar_today_rounded,
      inactiveIcon: Icons.calendar_today_outlined,
      label: 'Schedule',
    ),
    _NavItem(
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
      label: 'Account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF7048F6),
            AppColors.primary,
            Color(0xFF562EE3),
          ],
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.34),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double tabWidth = constraints.maxWidth / _items.length;
          return Stack(
            children: <Widget>[
              // Smooth sliding translucent capsule indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                left: currentIndex * tabWidth + 4,
                top: 2,
                bottom: 2,
                width: tabWidth - 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
              Row(
                children: List<Widget>.generate(_items.length, (int index) {
                  final _NavItem item = _items[index];
                  final bool isSelected = index == currentIndex;
                  return Expanded(
                    child: Semantics(
                      label: item.label,
                      selected: isSelected,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AnimatedSlide(
                              offset: isSelected
                                  ? const Offset(0, -0.06)
                                  : Offset.zero,
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutBack,
                              child: AnimatedScale(
                                scale: isSelected ? 1.14 : 0.98,
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutBack,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    isSelected
                                        ? item.activeIcon
                                        : item.inactiveIcon,
                                    key: ValueKey<bool>(isSelected),
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.68),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              width: isSelected ? 14 : 0,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
  });

  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
}
