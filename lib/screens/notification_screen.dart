import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Notification screen matching Figma node 69:349 (Unread & Read states).
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
    required this.userName,
    required this.tasks,
    required this.readIds,
    required this.onMarkAllRead,
    required this.onMarkRead,
    required this.onTaskTap,
    this.onOpenAdd,
    this.onOpenSearch,
  });

  final String userName;
  final List<TaskItem> tasks;
  final Set<String> readIds;
  final VoidCallback onMarkAllRead;
  final ValueChanged<String> onMarkRead;
  final ValueChanged<TaskItem> onTaskTap;
  final VoidCallback? onOpenAdd;
  final VoidCallback? onOpenSearch;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const Color _primaryPurple = Color(0xFF6C4CF1);
  static const Color _textDark = Color(0xFF252134);
  static const Color _textMuted = Color(0xFF746E82);
  static const Color _cardBg = Color(0xFFF7F7FA);
  static const Color _summaryBg = Color(0xFFF1EDFF);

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
    final List<TaskItem> sortedTasks = List<TaskItem>.from(widget.tasks)
      ..sort((TaskItem a, TaskItem b) => a.dueDate.compareTo(b.dueDate));
    final int unreadCount = sortedTasks
        .where((TaskItem t) => !_localReadIds.contains(t.id))
        .length;
    final bool allRead = unreadCount == 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: TopHeader(
                userName: widget.userName,
                activeAction: HeaderAction.notifications,
                onAddTap: widget.onOpenAdd,
                onNotificationTap: () => Navigator.of(context).pop(),
                onSearchTap: widget.onOpenSearch,
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SheetDragHandle(),
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Notification',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w600,
                                        height: 39 / 28,
                                        color: _textDark,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Stay on top of your task deadlines.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: () => Navigator.of(context).pop(),
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    height: 36,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF2F2F7),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Text(
                                      'Back',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _primaryPurple,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: _summaryBg,
                                borderRadius: BorderRadius.circular(20),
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
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: _primaryPurple,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        const Text(
                                          'Upcoming task deadlines',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: _textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  BounceTap(
                                    scaleDown: 0.94,
                                    onTap: _markAllRead,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(17),
                                      ),
                                      child: Text(
                                        allRead ? 'All read' : 'Mark all read',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: _primaryPurple,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Task reminders',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (sortedTasks.isEmpty)
                              Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 28),
                                decoration: BoxDecoration(
                                  color: _cardBg,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Center(
                                  child: Text(
                                    'No task reminders yet',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: _textMuted,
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
                                    padding: const EdgeInsets.only(bottom: 12),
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
                    SafeArea(
                      top: false,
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
                              color: _primaryPurple,
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: const Text(
                              'Back to tasks',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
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
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7FA),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: task.priority.monogramBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                task.monogram,
                style: TextStyle(
                  fontSize: task.monogram.length >= 3 ? 15 : 18,
                  fontWeight: FontWeight.w600,
                  color: task.priority.monogramForeground,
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
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF252134),
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(left: 8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF6C4CF1),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.deadlineSummary(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF746E82),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'View task',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6C4CF1),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: Color(0xFF6C4CF1),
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
