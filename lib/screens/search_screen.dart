import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Search tasks screen styled with tactile Fresh Canopy + Lime Sprout Neumorphism.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.userName,
    required this.tasks,
    required this.onTaskTap,
    this.onOpenSettings,
    this.onOpenAdd,
    this.onOpenNotifications,
  });

  final String userName;
  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onTaskTap;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenAdd;
  final VoidCallback? onOpenNotifications;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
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
    Theme.of(context);
    final List<TaskItem> results = _filteredTasks;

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
                      activeAction: HeaderAction.search,
                      onSettingsTap: widget.onOpenSettings,
                      onAddTap: widget.onOpenAdd,
                      onNotificationTap: widget.onOpenNotifications,
                      onSearchTap: () => Navigator.of(context).pop(),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Search tasks',
                                          style: TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.w700,
                                            height: 39 / 28,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Find a task. Make room for what matters.',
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
                                    onTap: () => Navigator.of(context).pop(),
                                    child: NeuPanel(
                                      shadowOffset: 3,
                                      shadowBlur: 7,
                                      borderRadius: BorderRadius.circular(18),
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
                                height: 58,
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 12, 0),
                                borderRadius: BorderRadius.circular(22),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.search_rounded,
                                      size: 22,
                                      color: AppColors.limeSprout,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: _queryController,
                                        onChanged: (_) => setState(() {}),
                                        cursorColor: AppColors.limeSprout,
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColors.textPrimary,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Search your tasks',
                                          hintStyle: TextStyle(
                                            fontSize: 15,
                                            color: AppColors.textMuted,
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                        ),
                                      ),
                                    ),
                                    BounceTap(
                                      scaleDown: 0.94,
                                      onTap: _handleClear,
                                      child: NeuPanel(
                                        shadowOffset: 2,
                                        shadowBlur: 6,
                                        borderRadius: BorderRadius.circular(16),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 7,
                                        ),
                                        child: Text(
                                          'Clear',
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
                              ),
                              const SizedBox(height: 18),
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
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SearchFilterChip(
                                      label: 'Process',
                                      isSelected:
                                          _statusFilter == TaskStatus.process,
                                      onTap: () => setState(
                                        () =>
                                            _statusFilter = TaskStatus.process,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      'Your tasks',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${results.length} ${results.length == 1 ? 'task' : 'tasks'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.limeSprout,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              if (results.isEmpty)
                                NeuInset(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 28),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Center(
                                    child: Text(
                                      'No matching tasks found',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: results.map((TaskItem task) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 14),
                                      child: _SearchResultCard(
                                        task: task,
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
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.limeSprout : NeuStyle.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? NeuStyle.limeGlow(offset: 2, blur: 8)
              : NeuStyle.softRaised(offset: 3, blur: 7),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.task,
    required this.onTap,
  });

  final TaskItem task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.97,
      onTap: onTap,
      child: NeuPanel(
        shadowOffset: 4,
        shadowBlur: 10,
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
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.deadlineSummary(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      NeuInset(
                        borderRadius: BorderRadius.circular(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: Text(
                          task.status.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.limeSprout,
                          ),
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
