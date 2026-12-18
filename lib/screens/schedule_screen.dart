import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    required this.tasks,
    required this.weekStartsOnMonday,
    required this.onTaskTap,
  });

  final List<TaskItem> tasks;
  final bool weekStartsOnMonday;
  final ValueChanged<TaskItem> onTaskTap;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime _focusedMonth = DateTime(2026, 11, 1);
  DateTime? _selectedDate;
  int _monthDirection = 1;

  static const List<String> _monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  void _changeMonth(int delta) {
    setState(() {
      _monthDirection = delta >= 0 ? 1 : -1;
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
      _selectedDate = null;
    });
  }

  List<DateTime> _buildCalendarDays() {
    final DateTime firstDayOfMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final int firstWeekday = firstDayOfMonth.weekday; // 1=Mon .. 7=Sun
    final int leadingDays =
        widget.weekStartsOnMonday ? firstWeekday - 1 : (firstWeekday % 7);

    final DateTime startDate =
        firstDayOfMonth.subtract(Duration(days: leadingDays));
    final int daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final int totalCells = ((leadingDays + daysInMonth) / 7).ceil() * 7;

    return List<DateTime>.generate(
      totalCells,
      (int i) => startDate.add(Duration(days: i)),
    );
  }

  TaskItem? _taskForDate(DateTime date) {
    for (final TaskItem task in widget.tasks) {
      if (task.dueDate.year == date.year &&
          task.dueDate.month == date.month &&
          task.dueDate.day == date.day) {
        return task;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final List<DateTime> calendarDays = _buildCalendarDays();
    final List<String> weekdayLabels = widget.weekStartsOnMonday
        ? const <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : const <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    final List<TaskItem> monthTasks = widget.tasks
        .where(
          (TaskItem t) =>
              t.dueDate.year == _focusedMonth.year &&
              t.dueDate.month == _focusedMonth.month &&
              (_selectedDate == null || t.dueDate.day == _selectedDate!.day),
        )
        .toList()
      ..sort((TaskItem a, TaskItem b) => a.dueDate.compareTo(b.dueDate));

    final String monthKey = '${_focusedMonth.year}-${_focusedMonth.month}';
    final String filterLabel = _selectedDate == null
        ? _monthNames[_focusedMonth.month - 1]
        : '${_selectedDate!.day} ${_monthNames[_focusedMonth.month - 1]}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const FadeSlideIn(
          offset: Offset(0, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Make room for what matters',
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
          delay: const Duration(milliseconds: 70),
          beginScale: 0.97,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    BounceTap(
                      scaleDown: 0.86,
                      onTap: () => _changeMonth(-1),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRect(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                            final bool isIncoming =
                                child.key == ValueKey<String>(monthKey);
                            final Offset begin = isIncoming
                                ? Offset(0.18 * _monthDirection, 0)
                                : Offset(-0.18 * _monthDirection, 0);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: begin,
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                            key: ValueKey<String>(monthKey),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    BounceTap(
                      scaleDown: 0.86,
                      onTap: () => _changeMonth(1),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: weekdayLabels
                      .map(
                        (String day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                ClipRect(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      final bool isIncoming =
                          child.key == ValueKey<String>('grid_$monthKey');
                      final Offset begin = isIncoming
                          ? Offset(0.08 * _monthDirection, 0)
                          : Offset(-0.08 * _monthDirection, 0);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: begin,
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: GridView.builder(
                      key: ValueKey<String>('grid_$monthKey'),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: calendarDays.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 4,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final DateTime date = calendarDays[index];
                        final bool isCurrentMonth =
                            date.month == _focusedMonth.month;
                        final TaskItem? taskOnDate =
                            isCurrentMonth ? _taskForDate(date) : null;
                        final bool isSelected = _selectedDate != null &&
                            _selectedDate!.year == date.year &&
                            _selectedDate!.month == date.month &&
                            _selectedDate!.day == date.day;

                        Color? circleColor;
                        Color textColor = isCurrentMonth
                            ? AppColors.textPrimary
                            : AppColors.textMuted;

                        if (taskOnDate != null) {
                          circleColor = taskOnDate.priority.color;
                          textColor = Colors.white;
                        } else if (isSelected) {
                          circleColor = AppColors.primary;
                          textColor = Colors.white;
                        }

                        return GestureDetector(
                          onTap: isCurrentMonth
                              ? () {
                                  setState(() {
                                    _selectedDate = isSelected ? null : date;
                                  });
                                }
                              : null,
                          child: Center(
                            child: AnimatedScale(
                              scale: isSelected ? 1.12 : 1.0,
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutBack,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: circleColor,
                                  shape: BoxShape.circle,
                                  border: isSelected && taskOnDate != null
                                      ? Border.all(
                                          color: AppColors.textPrimary,
                                          width: 2,
                                        )
                                      : null,
                                  boxShadow:
                                      (isSelected || taskOnDate != null) &&
                                              circleColor != null
                                          ? <BoxShadow>[
                                              BoxShadow(
                                                color: circleColor.withValues(
                                                  alpha:
                                                      isSelected ? 0.38 : 0.22,
                                                ),
                                                blurRadius: isSelected ? 10 : 6,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : const <BoxShadow>[],
                                ),
                                child: Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                        (taskOnDate != null || isSelected)
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FadeSlideIn(
          delay: const Duration(milliseconds: 140),
          offset: const Offset(0, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Task deadlines',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  filterLabel,
                  key: ValueKey<String>(filterLabel),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: monthTasks.isEmpty
                ? Container(
                    key: ValueKey<String>('empty_$filterLabel'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'No deadlines scheduled',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                : Column(
                    key: ValueKey<String>(
                      'list_${monthKey}_${_selectedDate?.day}',
                    ),
                    children: monthTasks
                        .asMap()
                        .entries
                        .map(
                          (MapEntry<int, TaskItem> entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: FadeSlideIn(
                              delay: Duration(milliseconds: 55 * entry.key),
                              duration: const Duration(milliseconds: 420),
                              offset: const Offset(0, 14),
                              child: BounceTap(
                                onTap: () => widget.onTaskTap(entry.value),
                                child: _DeadlineCard(task: entry.value),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ),
      ],
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({
    required this.task,
  });

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: task.priority.color,
              borderRadius: BorderRadius.circular(12),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: task.priority.color.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '${task.dueDate.day}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  task.status.label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: task.priority.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              task.priority.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
