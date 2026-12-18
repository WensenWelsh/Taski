import 'package:flutter/material.dart';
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
    final completedCount =
        tasks.where((t) => t.status == TaskStatus.done).length;
    final activeCount = tasks.length - completedCount;

    final highCount =
        tasks.where((t) => t.priority == TaskPriority.high).length;
    final mediumCount =
        tasks.where((t) => t.priority == TaskPriority.medium).length;
    final lowCount = tasks.where((t) => t.priority == TaskPriority.low).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Your space, your pace',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 16),
              Divider(
                color: Colors.white.withValues(alpha: 0.22),
                height: 1,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    '$activeCount active tasks',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 28),
                  Text(
                    '$completedCount completed',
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
        const Text(
          'Your priorities',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _PriorityInfoRow(priority: TaskPriority.high, count: highCount),
              const Divider(height: 22, color: AppColors.border),
              _PriorityInfoRow(
                priority: TaskPriority.medium,
                count: mediumCount,
              ),
              const Divider(height: 22, color: AppColors.border),
              _PriorityInfoRow(priority: TaskPriority.low, count: lowCount),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Preferences',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _PreferenceRow(
                title: 'Notifications',
                value: notificationsEnabled ? 'Enabled' : 'Disabled',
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
                onTap: onToggleWeekStart,
              ),
            ],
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
      children: [
        Container(
          width: 4,
          height: 32,
          decoration: BoxDecoration(
            color: priority.color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
        Text(
          '$count',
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
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                value,
                key: ValueKey(value),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
