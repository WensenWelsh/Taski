import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Notification screen styled with tactile Fresh Canopy + Lime Sprout Neumorphism.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
    required this.userName,
    required this.tasks,
    required this.readIds,
    required this.onMarkAllRead,
    required this.onMarkRead,
    required this.onTaskTap,
    this.onOpenSettings,
    this.onOpenAdd,
    this.onOpenSearch,
  });

  final String userName;
  final List<TaskItem> tasks;
  final Set<String> readIds;
  final VoidCallback onMarkAllRead;
  final ValueChanged<String> onMarkRead;
  final ValueChanged<TaskItem> onTaskTap;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenAdd;
  final VoidCallback? onOpenSearch;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Set<String> _localReadIds;

  @override
  void initState() {
    super.initState();
    _localReadIds = Set<String>.from(widget.readIds);
  }

  void _markAllRead() {
    setState(() {
      _localReadIds.addAll(widget.tasks.map((TaskItem t) => t.id));
    });
    widget.onMarkAllRead();
  }

  void _handleTaskTap(TaskItem task) {
    setState(() => _localReadIds.add(task.id));
    widget.onMarkRead(task.id);
    Navigator.of(context).pop();
    widget.onTaskTap(task);
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final List<TaskItem> sortedTasks = List<TaskItem>.from(widget.tasks)
      ..sort((TaskItem a, TaskItem b) => a.dueDate.compareTo(b.dueDate));
    final int unreadCount = sortedTasks
        .where((TaskItem t) => !_localReadIds.contains(t.id))
        .length;
    final bool allRead = unreadCount == 0;

    return Scaffold(
      body: NeuBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: TopHeader(
                      userName: widget.userName,
                      activeAction: HeaderAction.notifications,
                      onSettingsTap: widget.onOpenSettings,
                      onAddTap: widget.onOpenAdd,
                      onNotificationTap: () => Navigator.of(context).pop(),
                      onSearchTap: widget.onOpenSearch,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: NeuPanel(
                  shadowOffset: 8,
                  shadowBlur: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(34),
                  ),
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const SheetDragHandle(),
                                  const SizedBox(height: 18),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              'Notification',
                                              style: TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w700,
                                                height: 39 / 28,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              'Stay on top of your task deadlines.',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      BounceTap(
                                        scaleDown: 0.94,
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                        child: NeuPanel(
                                          shadowOffset: 3,
                                          shadowBlur: 7,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 18,
                                            vertical: 8,
                                          ),
                                          child: Text(
                                            'Back',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.limeSprout,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              const SizedBox(height: 22),
                              NeuInset(
                                borderRadius: BorderRadius.circular(20),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            allRead
                                                ? 'All caught up'
                                                : '$unreadCount ${unreadCount == 1 ? 'reminder' : 'reminders'}',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.limeSprout,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Upcoming task deadlines',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    BounceTap(
                                      scaleDown: 0.94,
                                      onTap: _markAllRead,
                                      child: Container(
                                        height: 36,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.limeSprout,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          boxShadow: NeuStyle.limeGlow(
                                            offset: 2,
                                            blur: 8,
                                          ),
                                        ),
                                        child: Text(
                                          allRead
                                              ? 'All read'
                                              : 'Mark all read',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Task reminders',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (sortedTasks.isEmpty)
                                NeuInset(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 28),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Center(
                                    child: Text(
                                      'No task reminders yet',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: sortedTasks.map((TaskItem task) {
                                    final bool isUnread =
                                        !_localReadIds.contains(task.id);
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 14),
                                      child: _ReminderCard(
                                        task: task,
                                        isUnread: isUnread,
                                        onTap: () => _handleTaskTap(task),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
                              child: BounceTap(
                                scaleDown: 0.97,
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  width: double.infinity,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.limeSprout,
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: NeuStyle.limeGlow(
                                      offset: 3,
                                      blur: 12,
                                    ),
                                  ),
                                  child: Text(
                                    'Back to tasks',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.task,
    required this.isUnread,
    required this.onTap,
  });

  final TaskItem task;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.97,
      onTap: onTap,
      child: NeuPanel(
        shadowOffset: 4,
        shadowBlur: 10,
        useLimeRim: isUnread,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            NeuInset(
              width: 48,
              height: 48,
              borderRadius: BorderRadius.circular(14),
              child: Center(
                child: Text(
                  task.monogram,
                  style: TextStyle(
                    fontSize: task.monogram.length >= 3 ? 15 : 18,
                    fontWeight: FontWeight.w700,
                    color: task.priority.color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          task.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 8),
                          decoration: BoxDecoration(
                            color: AppColors.limeSprout,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.deadlineSummary(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'View task',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.limeSprout,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: AppColors.limeSprout,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
