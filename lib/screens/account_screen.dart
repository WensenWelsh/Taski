import 'package:material_ui/material_ui.dart';

import '../core/theme/app_palette.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.userName,
    required this.tasks,
    required this.notificationsEnabled,
    required this.weekStartsOnMonday,
    required this.onToggleNotifications,
    required this.onToggleWeekStart,
    this.onLogout,
  });

  final String userName;
  final List<TaskItem> tasks;
  final bool notificationsEnabled;
  final bool weekStartsOnMonday;
  final VoidCallback onToggleNotifications;
  final VoidCallback onToggleWeekStart;
  final VoidCallback? onLogout;

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierColor: ThemeController.current.barrierColor,
      builder: (BuildContext dialogContext) {
        Theme.of(dialogContext);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: NeuPanel(
              shadowOffset: 8,
              shadowBlur: 18,
              borderRadius: BorderRadius.circular(28),
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Log out of Taski?',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'You will be returned to the Login screen. You can sign back in anytime.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.46,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: NeuStyle.surface,
                            borderRadius: BorderRadius.circular(23),
                            boxShadow: NeuStyle.softRaised(offset: 3, blur: 8),
                          ),
                          child: TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(23),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.highPriority,
                            borderRadius: BorderRadius.circular(23),
                            boxShadow: NeuStyle.softRaised(offset: 3, blur: 8),
                          ),
                          child: TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.cardDarkText,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(23),
                              ),
                            ),
                            child: const Text(
                              'Log out',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      onLogout?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final int completedCount =
        tasks.where((TaskItem t) => t.status == TaskStatus.done).length;
    final int activeCount = tasks.length - completedCount;

    final int highCount =
        tasks.where((TaskItem t) => t.priority == TaskPriority.high).length;
    final int mediumCount =
        tasks.where((TaskItem t) => t.priority == TaskPriority.medium).length;
    final int lowCount =
        tasks.where((TaskItem t) => t.priority == TaskPriority.low).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FadeSlideIn(
          offset: Offset(0, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Account',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your space, your pace',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FadeSlideIn(
          delay: const Duration(milliseconds: 60),
          beginScale: 0.96,
          child: AmbientPurpleCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  userName,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Personal workspace',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.limeSprout,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Divider(
                  color: Colors.white.withValues(alpha: 0.14),
                  height: 1,
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    AnimatedCountText(
                      value: activeCount,
                      suffix: ' active tasks',
                      duration: const Duration(milliseconds: 680),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 28),
                    AnimatedCountText(
                      value: completedCount,
                      suffix: ' completed',
                      duration: const Duration(milliseconds: 760),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.limeSprout,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: Duration(milliseconds: 120),
          offset: Offset(0, 10),
          child: Text(
            'Your priorities',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeSlideIn(
          delay: const Duration(milliseconds: 150),
          child: NeuPanel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            borderRadius: BorderRadius.circular(22),
            shadowOffset: 5,
            shadowBlur: 12,
            child: Column(
              children: <Widget>[
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  offset: const Offset(-10, 0),
                  child: _PriorityInfoRow(
                    priority: TaskPriority.high,
                    count: highCount,
                  ),
                ),
                Divider(height: 22, color: AppColors.divider),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 240),
                  offset: const Offset(-10, 0),
                  child: _PriorityInfoRow(
                    priority: TaskPriority.medium,
                    count: mediumCount,
                  ),
                ),
                Divider(height: 22, color: AppColors.divider),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  offset: const Offset(-10, 0),
                  child: _PriorityInfoRow(
                    priority: TaskPriority.low,
                    count: lowCount,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: Duration(milliseconds: 240),
          offset: Offset(0, 10),
          child: Text(
            'Preferences',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeSlideIn(
          delay: const Duration(milliseconds: 280),
          child: NeuPanel(
            borderRadius: BorderRadius.circular(22),
            shadowOffset: 5,
            shadowBlur: 12,
            child: Column(
              children: <Widget>[
                _PreferenceRow(
                  title: 'Notifications',
                  value: notificationsEnabled ? 'Enabled' : 'Disabled',
                  isHighlighted: notificationsEnabled,
                  onTap: onToggleNotifications,
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: AppColors.divider,
                ),
                _PreferenceRow(
                  title: 'Week starts on',
                  value: weekStartsOnMonday ? 'Monday' : 'Sunday',
                  isHighlighted: true,
                  onTap: onToggleWeekStart,
                ),
              ],
            ),
          ),
        ),
        if (onLogout != null) ...<Widget>[
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: const Duration(milliseconds: 340),
            child: BounceTap(
              scaleDown: 0.975,
              onTap: () => _confirmLogout(context),
              child: NeuPanel(
                shadowOffset: 4,
                shadowBlur: 11,
                borderRadius: BorderRadius.circular(22),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    NeuInset(
                      width: 42,
                      height: 42,
                      borderRadius: BorderRadius.circular(13),
                      child: const Icon(
                        Icons.logout_rounded,
                        size: 20,
                        color: AppColors.highPriority,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Log out',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.highPriority,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Return to sign in screen',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.highPriority,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PriorityInfoRow extends StatelessWidget {
  const _PriorityInfoRow({
    required this.priority,
    required this.count,
  });

  final TaskPriority priority;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 6, end: 32),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutBack,
          builder: (BuildContext context, double height, _) {
            return Container(
              width: 5,
              height: height,
              decoration: BoxDecoration(
                color: priority.color,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          },
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                priority.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                priority.description,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        AnimatedCountText(
          value: count,
          duration: const Duration(milliseconds: 620),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.limeSprout,
          ),
        ),
      ],
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.title,
    required this.value,
    required this.isHighlighted,
    required this.onTap,
  });

  final String title;
  final String value;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.98,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            NeuInset(
              isFocused: isHighlighted,
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder:
                    (Widget child, Animation<double> animation) =>
                        FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  value,
                  key: ValueKey<String>(value),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isHighlighted
                        ? AppColors.limeSprout
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
