import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.userName,
    required this.tasks,
    required this.notificationsEnabled,
    required this.weekStartsOnMonday,
    required this.onToggleNotifications,
    required this.onToggleWeekStart,
  });

  final String userName;
  final List<TaskItem> tasks;
  final bool notificationsEnabled;
  final bool weekStartsOnMonday;
  final VoidCallback onToggleNotifications;
  final VoidCallback onToggleWeekStart;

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
        const FadeSlideIn(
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
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 60),
          beginScale: 0.96,
          child: AmbientPurpleCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Personal workspace',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(
                  color: Colors.white.withValues(alpha: 0.24),
                  height: 1,
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    AnimatedCountText(
                      value: activeCount,
                      suffix: ' active tasks',
                      duration: const Duration(milliseconds: 680),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 28),
                    AnimatedCountText(
                      value: completedCount,
                      suffix: ' completed',
                      duration: const Duration(milliseconds: 760),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const FadeSlideIn(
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
        const SizedBox(height: 10),
        FadeSlideIn(
          delay: const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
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
                const Divider(height: 22, color: AppColors.border),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 240),
                  offset: const Offset(-10, 0),
                  child: _PriorityInfoRow(
                    priority: TaskPriority.medium,
                    count: mediumCount,
                  ),
                ),
                const Divider(height: 22, color: AppColors.border),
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
        const SizedBox(height: 22),
        const FadeSlideIn(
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
        const SizedBox(height: 10),
        FadeSlideIn(
          delay: const Duration(milliseconds: 280),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: <Widget>[
                _PreferenceRow(
                  title: 'Notifications',
                  value: notificationsEnabled ? 'Enabled' : 'Disabled',
                  isHighlighted: notificationsEnabled,
                  onTap: onToggleNotifications,
                ),
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: AppColors.border,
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
              width: 4,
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
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                priority.description,
                style: const TextStyle(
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
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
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
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: isHighlighted
                    ? AppColors.primarySoft
                    : AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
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
                        ? AppColors.primary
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
