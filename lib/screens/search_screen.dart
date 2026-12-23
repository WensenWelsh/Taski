import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Search tasks screen matching Figma node 69:393 (All / Process / Done / Query).
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.userName,
    required this.tasks,
    required this.onTaskTap,
    this.onOpenAdd,
    this.onOpenNotifications,
  });

  final String userName;
  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onTaskTap;
  final VoidCallback? onOpenAdd;
  final VoidCallback? onOpenNotifications;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color _primaryPurple = Color(0xFF6C4CF1);
  static const Color _textDark = Color(0xFF252134);
  static const Color _textMuted = Color(0xFF746E82);
  static const Color _fieldBg = Color(0xFFF2F2F7);
  static const Color _cardBg = Color(0xFFF7F7FA);
  static const Color _badgeBg = Color(0xFFEDE8FF);

  final TextEditingController _queryController = TextEditingController();
  TaskStatus? _statusFilter;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<TaskItem> get _filteredTasks {
    final String query = _queryController.text.trim().toLowerCase();
    return widget.tasks.where((TaskItem task) {
      if (_statusFilter != null && task.status != _statusFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return task.title.toLowerCase().contains(query) ||
          task.subject.toLowerCase().contains(query);
    }).toList()
      ..sort((TaskItem a, TaskItem b) => a.dueDate.compareTo(b.dueDate));
  }

  void _handleClear() {
    setState(() {
      _queryController.clear();
    });
  }

  void _handleTaskTap(TaskItem task) {
    Navigator.of(context).pop();
    widget.onTaskTap(task);
  }

  @override
  Widget build(BuildContext context) {
    final List<TaskItem> results = _filteredTasks;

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
                activeAction: HeaderAction.search,
                onAddTap: widget.onOpenAdd,
                onNotificationTap: widget.onOpenNotifications,
                onSearchTap: () => Navigator.of(context).pop(),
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
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'Search tasks',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w600,
                                          height: 39 / 28,
                                          color: _textDark,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Find a task. Make room for what matters.',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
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
                                      color: _fieldBg,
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
                              height: 60,
                              padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                              decoration: BoxDecoration(
                                color: _fieldBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.search_rounded,
                                    size: 22,
                                    color: Color(0xFF8E8E93),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _queryController,
                                      onChanged: (_) => setState(() {}),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: _textDark,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: 'Search your tasks',
                                        hintStyle: TextStyle(
                                          fontSize: 15,
                                          color: _textMuted,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  BounceTap(
                                    scaleDown: 0.94,
                                    onTap: _handleClear,
                                    child: Container(
                                      height: 34,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(17),
                                      ),
                                      child: const Text(
                                        'Clear',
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
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: _SearchFilterChip(
                                    label: 'All tasks',
                                    isSelected: _statusFilter == null,
                                    onTap: () =>
                                        setState(() => _statusFilter = null),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _SearchFilterChip(
                                    label: 'Process',
                                    isSelected:
                                        _statusFilter == TaskStatus.process,
                                    onTap: () => setState(
                                      () => _statusFilter = TaskStatus.process,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _SearchFilterChip(
                                    label: 'Done',
                                    isSelected:
                                        _statusFilter == TaskStatus.done,
                                    onTap: () => setState(
                                      () => _statusFilter = TaskStatus.done,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const Text(
                                  'Your tasks',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: _textDark,
                                  ),
                                ),
                                Text(
                                  '${results.length} ${results.length == 1 ? 'task' : 'tasks'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (results.isEmpty)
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
                                    'No matching tasks found',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: _textMuted,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Column(
                                children: results.map((TaskItem task) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _SearchResultCard(
                                      task: task,
                                      badgeBg: _badgeBg,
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

class _SearchFilterChip extends StatelessWidget {
  const _SearchFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C4CF1) : const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF252134),
          ),
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.task,
    required this.badgeBg,
    required this.onTap,
  });

  final TaskItem task;
  final Color badgeBg;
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
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF252134),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.deadlineSummary(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF746E82),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          task.status.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF6C4CF1),
                          ),
                        ),
                      ),
                      const Icon(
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
