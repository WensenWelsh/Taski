import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'animated_entrance.dart';
import 'neu_components.dart';

enum HeaderAction { none, settings, add, notifications, search }

class TopHeader extends StatefulWidget {
  const TopHeader({
    super.key,
    required this.userName,
    this.activeAction = HeaderAction.none,
    this.onSettingsTap,
    this.onAddTap,
    this.onNotificationTap,
    this.onSearchTap,
  });

  final String userName;
  final HeaderAction activeAction;
  final VoidCallback? onSettingsTap;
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
    Theme.of(context);
    final bool isNarrow = MediaQuery.sizeOf(context).width < 360;
    final double iconSize = isNarrow ? 36 : 40;
    final double gap = isNarrow ? 7 : 10;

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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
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
                  style: TextStyle(
                    fontSize: isNarrow ? 23 : 27,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _HeaderIconButton(
            icon: Icons.settings_rounded,
            tooltip: 'Settings',
            size: iconSize,
            isActive: widget.activeAction == HeaderAction.settings,
            onTap: widget.onSettingsTap ?? () {},
          ),
          SizedBox(width: gap),
          _HeaderIconButton(
            icon: Icons.add,
            tooltip: 'Add',
            size: iconSize,
            isActive: widget.activeAction == HeaderAction.add,
            onTap: widget.onAddTap ?? () {},
          ),
          SizedBox(width: gap),
          _HeaderIconButton(
            icon: Icons.notifications_rounded,
            tooltip: 'Notifications',
            size: iconSize,
            isActive: widget.activeAction == HeaderAction.notifications,
            onTap: widget.onNotificationTap ?? () {},
          ),
          SizedBox(width: gap),
          _HeaderIconButton(
            icon: Icons.search_rounded,
            tooltip: 'Search',
            size: iconSize,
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
    this.size = 40,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: BounceTap(
        scaleDown: 0.90,
        onTap: onTap,
        child: NeuCircleButton(
          size: size,
          isActive: isActive,
          child: Icon(
            icon,
            size: size < 38 ? 18 : 20,
            color: isActive ? AppColors.onPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
