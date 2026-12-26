import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    required this.tasks,
    required this.onTaskTap,
  });

  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onTaskTap;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<TaskStatus?> _filterOrder = <TaskStatus?>[
    null,
    TaskStatus.undone,
    TaskStatus.process,
    TaskStatus.done,
  ];

  TaskStatus? _selectedStatus;
  int _filterDirection = 1;

  int get _selectedIndex => _filterOrder.indexOf(_selectedStatus);

  void _selectStatus(TaskStatus? next) {
    if (next == _selectedStatus) return;
    final int currentIdx = _filterOrder.indexOf(_selectedStatus);
    final int nextIdx = _filterOrder.indexOf(next);
    setState(() {
      _filterDirection = nextIdx >= currentIdx ? 1 : -1;
      _selectedStatus = next;
    });
  }

  List<TaskItem> get _filteredTasks {
    if (_selectedStatus == null) return widget.tasks;
    return widget.tasks
        .where((TaskItem t) => t.status == _selectedStatus)
        .toList();
  }

  TaskItem? get _upNextTask {
    final List<TaskItem> active = widget.tasks
        .where((TaskItem t) => t.status != TaskStatus.done)
        .toList()
      ..sort((TaskItem a, TaskItem b) => a.dueDate.compareTo(b.dueDate));
    if (active.isNotEmpty) return active.first;
    return widget.tasks.isNotEmpty ? widget.tasks.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final List<TaskItem> filtered = _filteredTasks;
    final TaskItem? upNext = _upNextTask;
    final String filterKey = _selectedStatus?.name ?? 'all';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FadeSlideIn(
          offset: const Offset(0, 10),
          beginScale: 0.99,
          child: _SlidingStatusFilterBar(
            selectedIndex: _selectedIndex,
            onSelect: (int index) => _selectStatus(_filterOrder[index]),
          ),
        ),
        const SizedBox(height: 22),
        FadeSlideIn(
          delay: const Duration(milliseconds: 50),
          offset: const Offset(0, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Task Priority',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder:
                    (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0, -0.3 * _filterDirection),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  '${filtered.length} ${filtered.length == 1 ? 'task' : 'tasks'}',
                  key: ValueKey<String>('${filterKey}_${filtered.length}'),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.limeSprout,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSize(
          duration: const Duration(milliseconds: 440),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 440),
              switchInCurve: Curves.easeOutQuart,
              switchOutCurve: Curves.easeInOutCubic,
              layoutBuilder:
                  (Widget? currentChild, List<Widget> previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    ...previousChildren,
                    ?currentChild,
                  ],
                );
              },
              transitionBuilder: (Widget child, Animation<double> animation) {
                final bool isIncoming = child.key == ValueKey<String>(filterKey);
                final Offset beginOffset = isIncoming
                    ? Offset(0.08 * _filterDirection, 0.0)
                    : Offset(-0.06 * _filterDirection, 0.0);

                final Animation<Offset> slide = Tween<Offset>(
                  begin: beginOffset,
                  end: Offset.zero,
                ).animate(animation);
                final Animation<double> scale = Tween<double>(
                  begin: isIncoming ? 0.96 : 0.98,
                  end: 1.0,
                ).animate(animation);

                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: slide,
                    child: ScaleTransition(
                      scale: scale,
                      child: child,
                    ),
                  ),
                );
              },
              child: filtered.isEmpty
                  ? NeuInset(
                      key: ValueKey<String>(filterKey),
                      padding: const EdgeInsets.symmetric(vertical: 34),
                      borderRadius: BorderRadius.circular(22),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.inbox_outlined,
                              size: 36,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No tasks in this status',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      key: ValueKey<String>(filterKey),
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                        final double textScale =
                            MediaQuery.textScalerOf(context).scale(1.0);
                        final int columns = constraints.maxWidth >= 580 ? 3 : 2;
                        final double aspectRatio = columns == 3
                            ? (textScale > 1.15 ? 0.92 : 1.02)
                            : ((constraints.maxWidth < 330 || textScale > 1.15)
                                ? 0.78
                                : 0.94);

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(2),
                          itemCount: filtered.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: aspectRatio,
                          ),
                          itemBuilder: (BuildContext context, int index) {
                            final TaskItem task = filtered[index];
                            return FadeSlideIn(
                              key: ValueKey<String>('${filterKey}_${task.id}'),
                              delay: Duration(milliseconds: 70 * index),
                              duration: const Duration(milliseconds: 520),
                              offset: Offset(10.0 * _filterDirection, 14),
                              beginScale: 0.94,
                              curve: Curves.easeOutQuart,
                              child: BounceTap(
                                scaleDown: 0.955,
                                onTap: () => widget.onTaskTap(task),
                                child: _PriorityTaskCard(task: task),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: Duration(milliseconds: 140),
          offset: Offset(0, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Up next',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Today',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (upNext != null)
          FadeSlideIn(
            delay: const Duration(milliseconds: 210),
            duration: const Duration(milliseconds: 460),
            offset: const Offset(0, 16),
            child: BounceTap(
              onTap: () => widget.onTaskTap(upNext),
              child: _UpNextCard(task: upNext),
            ),
          ),
      ],
    );
  }
}

/// Recessed Neumorphic tray with gliding Lime Sprout capsule for All / Undone / Process / Done.
class _SlidingStatusFilterBar extends StatelessWidget {
  const _SlidingStatusFilterBar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<String> _labels = <String>[
    'All',
    'Undone',
    'Process',
    'Done',
  ];

  static const List<double> _weights = <double>[0.74, 1.08, 1.08, 0.92];
  static const double _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final double totalWeight =
        _weights.fold<double>(0, (double a, double b) => a + b);

    return NeuInset(
      height: 46,
      padding: const EdgeInsets.all(4),
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double usableWidth =
              constraints.maxWidth - _gap * (_labels.length - 1);

          final List<double> widths = _weights
              .map((double w) => usableWidth * (w / totalWeight))
              .toList();

          final List<double> lefts = <double>[];
          double cursor = 0;
          for (int i = 0; i < widths.length; i++) {
            lefts.add(cursor);
            cursor += widths[i] + _gap;
          }

          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              AnimatedPositioned(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                left: lefts[selectedIndex],
                width: widths[selectedIndex],
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        NeuStyle.accentLight,
                        AppColors.limeSprout,
                        NeuStyle.accentDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: NeuStyle.limeGlow(offset: 2, blur: 8),
                  ),
                ),
              ),
              for (int i = 0; i < _labels.length; i++)
                Positioned(
                  left: lefts[i],
                  width: widths[i],
                  top: 0,
                  bottom: 0,
                  child: BounceTap(
                    scaleDown: 0.95,
                    onTap: () => onSelect(i),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: i == selectedIndex
                                  ? AppColors.onPrimary
                                  : AppColors.textSecondary,
                            ),
                            child: Text(
                              _labels[i],
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PriorityTaskCard extends StatelessWidget {
  const _PriorityTaskCard({
    required this.task,
  });

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final Color cardColor = task.priority.color;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: NeuStyle.raised(offset: 5, blur: 12),
      ),
      child: ClipPath(
        clipper: _TicketCardClipper(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color.lerp(cardColor, Colors.white, 0.14)!,
                cardColor,
              ],
            ),
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints cardConstraints) {
              final bool isCompactCard = cardConstraints.maxWidth < 148;
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  isCompactCard ? 12 : 16,
                  isCompactCard ? 11 : 14,
                  isCompactCard ? 12 : 16,
                  isCompactCard ? 11 : 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.56),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            task.formattedNumber,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardDarkText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            task.priority.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardDarkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isCompactCard ? 14.5 : 17,
                        height: 1.18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardDarkText,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      task.formattedDueDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.cardDarkText.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.status.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardDarkText,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TicketCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double cornerRadius = 22.0;
    const double notchRadius = 7.0;
    final double notchCenterY = size.height * 0.62;

    final Path path = Path()
      ..moveTo(cornerRadius, 0)
      ..lineTo(size.width - cornerRadius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, cornerRadius)
      ..lineTo(size.width, notchCenterY - notchRadius)
      ..arcToPoint(
        Offset(size.width, notchCenterY + notchRadius),
        radius: const Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(size.width, size.height - cornerRadius)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - cornerRadius,
        size.height,
      )
      ..lineTo(cornerRadius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - cornerRadius)
      ..lineTo(0, notchCenterY + notchRadius)
      ..arcToPoint(
        Offset(0, notchCenterY - notchRadius),
        radius: const Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(0, cornerRadius)
      ..quadraticBezierTo(0, 0, cornerRadius, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _UpNextCard extends StatelessWidget {
  const _UpNextCard({
    required this.task,
  });

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    return NeuPanel(
      borderRadius: BorderRadius.circular(20),
      shadowOffset: 5,
      shadowBlur: 12,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: <Widget>[
          NeuInset(
            width: 44,
            height: 44,
            borderRadius: BorderRadius.circular(13),
            child: Center(
              child: Text(
                task.dueDate.day.toString(),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: task.priority.color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${task.priority.label} priority • ${task.status.detailLabel}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.limeSprout,
          ),
        ],
      ),
    );
  }
}
