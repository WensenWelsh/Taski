import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({
    super.key,
    required this.tasks,
  });

  final List<TaskItem> tasks;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _replaySeed = 0;

  void _replayBars() {
    setState(() => _replaySeed++);
  }

  @override
  Widget build(BuildContext context) {
    final List<TaskItem> tasks = widget.tasks;
    final int total = tasks.length;
    final int doneCount =
        tasks.where((TaskItem t) => t.status == TaskStatus.done).length;
    final int processCount =
        tasks.where((TaskItem t) => t.status == TaskStatus.process).length;
    final int undoneCount =
        tasks.where((TaskItem t) => t.status == TaskStatus.undone).length;

    final double progress = total == 0 ? 0.0 : doneCount / total;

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
          duration: Duration(milliseconds: 620),
          offset: Offset(0, 12),
          curve: Curves.easeOutCubic,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Statistics',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your progress at a glance',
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
          delay: const Duration(milliseconds: 110),
          duration: const Duration(milliseconds: 680),
          offset: const Offset(0, 18),
          beginScale: 0.96,
          curve: Curves.easeOutCubic,
          child: BounceTap(
            scaleDown: 0.985,
            onTap: _replayBars,
            child: AmbientPurpleCard(
              child: _CompletionProgressContent(
                key: ValueKey<int>(_replaySeed),
                doneCount: doneCount,
                total: total,
                progress: progress,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const FadeSlideIn(
          delay: Duration(milliseconds: 220),
          duration: Duration(milliseconds: 620),
          offset: Offset(0, 12),
          curve: Curves.easeOutCubic,
          child: Text(
            'By priority',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        FadeSlideIn(
          delay: const Duration(milliseconds: 270),
          duration: const Duration(milliseconds: 680),
          offset: const Offset(0, 18),
          beginScale: 0.97,
          curve: Curves.easeOutCubic,
          child: GestureDetector(
            onTap: _replayBars,
            child: Container(
              padding: const EdgeInsets.all(16),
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
                  _PriorityBreakdownRow(
                    key: ValueKey<String>('high_$_replaySeed'),
                    priority: TaskPriority.high,
                    count: highCount,
                    total: total,
                    delay: const Duration(milliseconds: 480),
                  ),
                  const SizedBox(height: 14),
                  _PriorityBreakdownRow(
                    key: ValueKey<String>('med_$_replaySeed'),
                    priority: TaskPriority.medium,
                    count: mediumCount,
                    total: total,
                    delay: const Duration(milliseconds: 680),
                  ),
                  const SizedBox(height: 14),
                  _PriorityBreakdownRow(
                    key: ValueKey<String>('low_$_replaySeed'),
                    priority: TaskPriority.low,
                    count: lowCount,
                    total: total,
                    delay: const Duration(milliseconds: 880),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const FadeSlideIn(
          delay: Duration(milliseconds: 350),
          duration: Duration(milliseconds: 620),
          offset: Offset(0, 12),
          curve: Curves.easeOutCubic,
          child: Text(
            'Task status',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                duration: const Duration(milliseconds: 680),
                offset: const Offset(0, 18),
                beginScale: 0.94,
                curve: Curves.easeOutCubic,
                child: _StatusCountCard(
                  count: undoneCount,
                  label: 'Undone',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 510),
                duration: const Duration(milliseconds: 680),
                offset: const Offset(0, 18),
                beginScale: 0.94,
                curve: Curves.easeOutCubic,
                child: _StatusCountCard(
                  count: processCount,
                  label: 'Process',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 620),
                duration: const Duration(milliseconds: 680),
                offset: const Offset(0, 18),
                beginScale: 0.94,
                curve: Curves.easeOutCubic,
                child: _StatusCountCard(
                  count: doneCount,
                  label: 'Done',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const FadeSlideIn(
          delay: Duration(milliseconds: 700),
          duration: Duration(milliseconds: 650),
          offset: Offset(0, 10),
          curve: Curves.easeOutCubic,
          child: Text(
            'Every completed task is a step forward.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompletionProgressContent extends StatefulWidget {
  const _CompletionProgressContent({
    super.key,
    required this.doneCount,
    required this.total,
    required this.progress,
  });

  final int doneCount;
  final int total;
  final double progress;

  @override
  State<_CompletionProgressContent> createState() =>
      _CompletionProgressContentState();
}

class _CompletionProgressContentState extends State<_CompletionProgressContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fillController;
  late final Animation<double> _fillAnim;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _fillAnim = Tween<double>(begin: 0, end: widget.progress).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOutCubic),
    );
    Future<void>.delayed(const Duration(milliseconds: 340), () {
      if (mounted) _fillController.forward();
    });
  }

  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fillAnim,
      builder: (BuildContext context, _) {
        final double currentProgress = _fillAnim.value;
        final int animatedPercent = (currentProgress * 100).round();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'TASKS COMPLETED',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '${widget.doneCount} of ${widget.total}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '$animatedPercent%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _SlidingProgressBar(
              value: currentProgress,
              fillColor: Colors.white,
              trackColor: Colors.white.withValues(alpha: 0.24),
              shimmerColor: const Color(0xFFE7DEFF),
              height: 9,
              showGlow: true,
            ),
          ],
        );
      },
    );
  }
}

class _PriorityBreakdownRow extends StatefulWidget {
  const _PriorityBreakdownRow({
    super.key,
    required this.priority,
    required this.count,
    required this.total,
    required this.delay,
  });

  final TaskPriority priority;
  final int count;
  final int total;
  final Duration delay;

  @override
  State<_PriorityBreakdownRow> createState() => _PriorityBreakdownRowState();
}

class _PriorityBreakdownRowState extends State<_PriorityBreakdownRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fillController;
  late final Animation<double> _fillAnim;

  @override
  void initState() {
    super.initState();
    final double ratio = widget.total == 0 ? 0.0 : widget.count / widget.total;
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fillAnim = Tween<double>(begin: 0, end: ratio).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOutCubic),
    );
    Future<void>.delayed(widget.delay, () {
      if (mounted) _fillController.forward();
    });
  }

  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: widget.priority.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 68,
          child: Text(
            widget.priority.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _fillAnim,
            builder: (BuildContext context, _) {
              return _SlidingProgressBar(
                value: _fillAnim.value,
                fillColor: widget.priority.color,
                trackColor: AppColors.background,
                shimmerColor: Color.lerp(
                  widget.priority.color,
                  Colors.white,
                  0.32,
                )!,
                height: 8,
              );
            },
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 18,
          child: Text(
            '${widget.count}',
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Velvety left-to-right sliding progress bar with a slow, subtle silk light sheen.
class _SlidingProgressBar extends StatefulWidget {
  const _SlidingProgressBar({
    required this.value,
    required this.fillColor,
    required this.trackColor,
    required this.shimmerColor,
    this.height = 8,
    this.showGlow = false,
  });

  final double value;
  final Color fillColor;
  final Color trackColor;
  final Color shimmerColor;
  final double height;
  final bool showGlow;

  @override
  State<_SlidingProgressBar> createState() => _SlidingProgressBarState();
}

class _SlidingProgressBarState extends State<_SlidingProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..repeat();
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double clamped = widget.value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final double fillWidth = maxWidth * clamped;

        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.height),
          child: Container(
            height: widget.height,
            width: maxWidth,
            color: widget.trackColor,
            alignment: Alignment.centerLeft,
            child: fillWidth <= 0.5
                ? const SizedBox.shrink()
                : AnimatedBuilder(
                    animation: _sweepController,
                    builder: (BuildContext context, _) {
                      final double eased = Curves.easeInOutSine.transform(
                        _sweepController.value,
                      );
                      final double slideX = -1.8 + eased * 4.6;
                      return Container(
                        width: fillWidth,
                        height: widget.height,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(widget.height),
                          boxShadow: widget.showGlow
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color:
                                        widget.fillColor.withValues(alpha: 0.4),
                                    blurRadius: 8,
                                  ),
                                ]
                              : const <BoxShadow>[],
                          gradient: LinearGradient(
                            begin: Alignment(slideX - 0.9, 0),
                            end: Alignment(slideX + 0.9, 0),
                            stops: const <double>[0.0, 0.35, 0.5, 0.65, 1.0],
                            colors: <Color>[
                              widget.fillColor,
                              widget.fillColor,
                              widget.shimmerColor,
                              widget.fillColor,
                              widget.fillColor,
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _StatusCountCard extends StatelessWidget {
  const _StatusCountCard({
    required this.count,
    required this.label,
  });

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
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
        child: Column(
          children: <Widget>[
            AnimatedCountText(
              value: count,
              duration: const Duration(milliseconds: 1100),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
