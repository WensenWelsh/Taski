import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'animated_entrance.dart';

enum HeaderAction { none, add, notifications, search }

class TopHeader extends StatefulWidget {
  const TopHeader({
    super.key,
    required this.userName,
    this.activeAction = HeaderAction.none,
    this.onAddTap,
    this.onNotificationTap,
    this.onSearchTap,
  });

  final String userName;
  final HeaderAction activeAction;
  final VoidCallback? onAddTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSearchTap;

  @override
  State<TopHeader> createState() => _TopHeaderState();
}

class _TopHeaderState extends State<TopHeader> {
  late String _greeting;
  Timer? _clockTimer;

  static String greetingForTime(DateTime now) {
    final int hour = now.hour;
    if (hour >= 5 && hour < 12) return 'Good Morning,';
    if (hour >= 12 && hour < 17) return 'Good Afternoon,';
    if (hour >= 17 && hour < 21) return 'Good Evening,';
    return 'Good Night,';
  }

  @override
  void initState() {
    super.initState();
    _greeting = greetingForTime(DateTime.now());
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      final String next = greetingForTime(DateTime.now());
      if (mounted && next != _greeting) {
        setState(() => _greeting = next);
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      duration: const Duration(milliseconds: 420),
      offset: const Offset(0, -10),
      beginScale: 0.99,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _greeting,
                    key: ValueKey<String>(_greeting),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          _HeaderIconButton(
            icon: Icons.add,
            tooltip: 'Add',
            isActive: widget.activeAction == HeaderAction.add,
            onTap: widget.onAddTap ?? () {},
          ),
          const SizedBox(width: 10),
          _HeaderIconButton(
            icon: Icons.notifications_rounded,
            tooltip: 'Notifications',
            isActive: widget.activeAction == HeaderAction.notifications,
            onTap: widget.onNotificationTap ?? () {},
          ),
          const SizedBox(width: 10),
          _HeaderIconButton(
            icon: Icons.search_rounded,
            tooltip: 'Search',
            isActive: widget.activeAction == HeaderAction.search,
            onTap: widget.onSearchTap ?? () {},
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: BounceTap(
        scaleDown: 0.90,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: isActive
                    ? AppColors.primary.withValues(alpha: 0.30)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: isActive ? 12 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 20,
            color: isActive ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
