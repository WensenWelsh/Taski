import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'neu_components.dart';

/// Sculpted floating Neumorphic navigation dock with sliding Lime Sprout capsule.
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
    Theme.of(context);
    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: NeuPanel(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          padding: const EdgeInsets.all(6),
          borderRadius: BorderRadius.circular(36),
          shadowOffset: 6,
          shadowBlur: 16,
          child: SizedBox(
            height: 56,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double tabWidth = constraints.maxWidth / _items.length;
                return Stack(
                  children: <Widget>[
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutCubic,
                      left: currentIndex * tabWidth + 3,
                      top: 2,
                      bottom: 2,
                      width: tabWidth - 6,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              NeuStyle.accentLight,
                              AppColors.limeSprout,
                              NeuStyle.accentDark,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: NeuStyle.limeGlow(offset: 2, blur: 10),
                        ),
                      ),
                    ),
                    Row(
                      children:
                          List<Widget>.generate(_items.length, (int index) {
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
                                        ? const Offset(0, -0.04)
                                        : Offset.zero,
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutBack,
                                    child: AnimatedScale(
                                      scale: isSelected ? 1.12 : 0.98,
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutBack,
                                      child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        child: Icon(
                                          isSelected
                                              ? item.activeIcon
                                              : item.inactiveIcon,
                                          key: ValueKey<bool>(isSelected),
                                          color: isSelected
                                              ? AppColors.onPrimary
                                              : AppColors.textSecondary,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutCubic,
                                    width: isSelected ? 14 : 0,
                                    height: 3.5,
                                    decoration: BoxDecoration(
                                      color: AppColors.onPrimary,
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
          ),
        ),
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
