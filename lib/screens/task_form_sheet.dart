import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/neu_components.dart';
import '../widgets/remove_task_dialog.dart';
import '../widgets/sheet_drag_handle.dart';
import '../widgets/top_header.dart';

/// Result action returned from [TaskFormScreen].
enum TaskFormResultType { save, remove }

class TaskFormResult {
  const TaskFormResult.save(this.task) : type = TaskFormResultType.save;
  const TaskFormResult.remove()
      : type = TaskFormResultType.remove,
        task = null;

  final TaskFormResultType type;
  final TaskItem? task;
}

/// Add Task and Edit Task sculpted Neumorphism screen.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.userName,
    this.existingTask,
    this.nextNumber = 1,
    this.onOpenSettings,
    this.onOpenNotifications,
    this.onOpenSearch,
  });

  final String userName;
  final TaskItem? existingTask;
  final int nextNumber;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSearch;

  bool get isEditing => existingTask != null;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subjectController;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  late TaskPriority _priority;
  late TaskStatus _status;

  @override
  void initState() {
    super.initState();
    final TaskItem? task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _subjectController = TextEditingController(text: task?.subject ?? '');
    _dueDate = task?.dueDate;
    _dueTime = task?.dueTime;
    _priority = task?.priority ?? TaskPriority.medium;
    _status = task?.status ?? TaskStatus.undone;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime initial = _dueDate ?? DateTime(2026, 11, 10);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay initial = _dueTime ?? const TimeOfDay(hour: 9, minute: 0);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      setState(() => _dueTime = picked);
    }
  }

  String get _dateDisplayText {
    final DateTime? date = _dueDate;
    if (date == null) return 'DD/MM/YYYY';
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String get _timeDisplayText {
    final TimeOfDay? time = _dueTime;
    if (time == null) return 'HH:MM';
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final DateTime resolvedDate = _dueDate ?? DateTime.now();
    final TaskItem? existing = widget.existingTask;
    final TaskItem resultTask = existing != null
        ? existing.copyWith(
            title: _titleController.text.trim(),
            subject: _subjectController.text.trim(),
            priority: _priority,
            status: _status,
            dueDate: resolvedDate,
            dueTime: _dueTime,
            clearDueTime: _dueTime == null,
          )
        : TaskItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            number: widget.nextNumber,
            title: _titleController.text.trim(),
            subject: _subjectController.text.trim(),
            priority: _priority,
            status: _status,
            dueDate: resolvedDate,
            dueTime: _dueTime,
          );

    Navigator.of(context).pop(TaskFormResult.save(resultTask));
  }

  Future<void> _handleCancelOrRemove() async {
    if (!widget.isEditing) {
      Navigator.of(context).pop();
      return;
    }
    final bool confirmed = await showRemoveTaskConfirmation(context);
    if (confirmed && mounted) {
      Navigator.of(context).pop(const TaskFormResult.remove());
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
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
                      activeAction: widget.isEditing
                          ? HeaderAction.none
                          : HeaderAction.add,
                      onSettingsTap: widget.onOpenSettings,
                      onAddTap: () => Navigator.of(context).pop(),
                      onNotificationTap: widget.onOpenNotifications,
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
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(28, 18, 28, 32),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const SheetDragHandle(),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      widget.isEditing
                                          ? 'Edit Task'
                                          : 'Add Task',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  _SheetBackPill(
                                    onTap: () => Navigator.of(context).pop(),
                                  ),
                                ],
                              ),
                          const SizedBox(height: 20),
                          const _FieldLabel('Title'),
                          const SizedBox(height: 6),
                          NeuInset(
                            borderRadius: BorderRadius.circular(50),
                            child: TextFormField(
                              controller: _titleController,
                              textInputAction: TextInputAction.next,
                              cursorColor: AppColors.limeSprout,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                              decoration: _pillInputDecoration('Task title'),
                              validator: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter a task title';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          const _FieldLabel('Subject'),
                          const SizedBox(height: 6),
                          NeuInset(
                            borderRadius: BorderRadius.circular(50),
                            child: TextFormField(
                              controller: _subjectController,
                              textInputAction: TextInputAction.done,
                              cursorColor: AppColors.limeSprout,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                              decoration:
                                  _pillInputDecoration('Course or topic'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const _FieldLabel('Deadline'),
                          const SizedBox(height: 6),
                          _PickerPillField(
                            text: _dateDisplayText,
                            isPlaceholder: _dueDate == null,
                            icon: Icons.calendar_today_outlined,
                            onTap: _pickDate,
                          ),
                          const SizedBox(height: 14),
                          const _FieldLabel('Time'),
                          const SizedBox(height: 6),
                          _PickerPillField(
                            text: _timeDisplayText,
                            isPlaceholder: _dueTime == null,
                            icon: Icons.access_time_rounded,
                            onTap: _pickTime,
                          ),
                          const SizedBox(height: 18),
                          const _FieldLabel('Priority'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <TaskPriority>[
                              TaskPriority.low,
                              TaskPriority.medium,
                              TaskPriority.high,
                            ].map((TaskPriority priority) {
                              final bool isSelected = _priority == priority;
                              return _SelectableDotPill(
                                label: priority.shortLabel,
                                backgroundColor: priority.color,
                                textColor: AppColors.cardDarkText,
                                dotColor: AppColors.cardDarkText,
                                isSelected: isSelected,
                                onTap: () =>
                                    setState(() => _priority = priority),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          const _FieldLabel('Status'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: TaskStatus.values.map((TaskStatus status) {
                              final bool isSelected = _status == status;
                              return _SelectableDotPill(
                                label: status.label,
                                backgroundColor: isSelected
                                    ? AppColors.limeSprout
                                    : NeuStyle.surface,
                                textColor: isSelected
                                    ? AppColors.onPrimary
                                    : AppColors.textPrimary,
                                dotColor: AppColors.onPrimary,
                                isSelected: isSelected,
                                useNeuRaised: !isSelected,
                                onTap: () => setState(() => _status = status),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 28),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: BounceTap(
                                  scaleDown: 0.96,
                                  onTap: _handleCancelOrRemove,
                                  child: Container(
                                    height: 56,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.highPriority,
                                      borderRadius: BorderRadius.circular(50),
                                      boxShadow: NeuStyle.softRaised(
                                        offset: 4,
                                        blur: 10,
                                      ),
                                    ),
                                    child: Text(
                                      widget.isEditing ? 'Remove' : 'Cancel',
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.cardDarkText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: BounceTap(
                                  scaleDown: 0.96,
                                  onTap: _handleSave,
                                  child: Container(
                                    height: 56,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.limeSprout,
                                      borderRadius: BorderRadius.circular(50),
                                      boxShadow: NeuStyle.limeGlow(
                                        offset: 4,
                                        blur: 12,
                                      ),
                                    ),
                                    child: Text(
                                      'Save',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onPrimary,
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
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _pillInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
      ),
      errorStyle: const TextStyle(
        color: Color(0xFFFFB0A6),
        fontSize: 12,
      ),
      filled: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _PickerPillField extends StatelessWidget {
  const _PickerPillField({
    required this.text,
    required this.isPlaceholder,
    required this.icon,
    required this.onTap,
  });

  final String text;
  final bool isPlaceholder;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: NeuInset(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        borderRadius: BorderRadius.circular(50),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isPlaceholder
                    ? AppColors.textMuted
                    : AppColors.textPrimary,
              ),
            ),
            Icon(
              icon,
              size: 22,
              color: AppColors.limeSprout,
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableDotPill extends StatelessWidget {
  const _SelectableDotPill({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.dotColor,
    required this.isSelected,
    required this.onTap,
    this.useNeuRaised = false,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color dotColor;
  final bool isSelected;
  final VoidCallback onTap;
  final bool useNeuRaised;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.94,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? NeuStyle.softRaised(offset: 3, blur: 9)
              : (useNeuRaised
                  ? NeuStyle.softRaised(offset: 3, blur: 7)
                  : const <BoxShadow>[]),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (isSelected) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SheetBackPill extends StatelessWidget {
  const _SheetBackPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      scaleDown: 0.94,
      onTap: onTap,
      child: NeuPanel(
        shadowOffset: 3,
        shadowBlur: 7,
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Text(
          'Back',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.limeSprout,
          ),
        ),
      ),
    );
  }
}
