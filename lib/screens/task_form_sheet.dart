import 'package:material_ui/material_ui.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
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

/// Add Task (Figma 69:222) and Edit Task (Figma 69:285) sheet screen.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.userName,
    this.existingTask,
    this.nextNumber = 1,
    this.onOpenNotifications,
    this.onOpenSearch,
  });

  final String userName;
  final TaskItem? existingTask;
  final int nextNumber;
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

  static const Color _primaryPurple = Color(0xFF6C4CF1);
  static const Color _coral = Color(0xFFFF6B5E);
  static const Color _fieldFill = Color(0xFFF2F2F7);
  static const Color _labelGray = Color(0xFF8E8E93);
  static const Color _lowGreen = Color(0xFF5CC16B);
  static const Color _midAmber = Color(0xFFFFC44D);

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

  Color _priorityChipColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return _lowGreen;
      case TaskPriority.medium:
        return _midAmber;
      case TaskPriority.high:
        return _coral;
    }
  }

  @override
  Widget build(BuildContext context) {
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
                activeAction:
                    widget.isEditing ? HeaderAction.none : HeaderAction.add,
                onAddTap: widget.isEditing
                    ? () => Navigator.of(context).pop()
                    : () => Navigator.of(context).pop(),
                onNotificationTap: widget.onOpenNotifications,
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
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(28, 18, 28, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SheetDragHandle(),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              widget.isEditing ? 'Edit Task' : 'Add Task',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            _SheetBackPill(
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const _FieldLabel('Title'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF252134),
                          ),
                          decoration: _pillInputDecoration('Task title'),
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a task title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        const _FieldLabel('Subject'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _subjectController,
                          textInputAction: TextInputAction.done,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF252134),
                          ),
                          decoration: _pillInputDecoration('Course or topic'),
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
                          spacing: 8,
                          runSpacing: 8,
                          children: <TaskPriority>[
                            TaskPriority.low,
                            TaskPriority.medium,
                            TaskPriority.high,
                          ].map((TaskPriority priority) {
                            final bool isSelected = _priority == priority;
                            return _SelectableDotPill(
                              label: priority.shortLabel,
                              backgroundColor: _priorityChipColor(priority),
                              textColor: Colors.black,
                              isSelected: isSelected,
                              onTap: () => setState(() => _priority = priority),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        const _FieldLabel('Status'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: TaskStatus.values.map((TaskStatus status) {
                            final bool isSelected = _status == status;
                            return _SelectableDotPill(
                              label: status.label,
                              backgroundColor: _primaryPurple,
                              textColor: Colors.white,
                              isSelected: isSelected,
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
                                  height: 58,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _coral,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    widget.isEditing ? 'Remove' : 'Cancel',
                                    style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: BounceTap(
                                scaleDown: 0.96,
                                onTap: _handleSave,
                                child: Container(
                                  height: 58,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _primaryPurple,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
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
          ],
        ),
      ),
    );
  }

  InputDecoration _pillInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: _labelGray,
      ),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: _coral, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: const BorderSide(color: _coral, width: 1.5),
      ),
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
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: Color(0xFF8E8E93),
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
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              text,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: isPlaceholder
                    ? const Color(0xFF8E8E93)
                    : const Color(0xFF252134),
              ),
            ),
            Icon(
              icon,
              size: 24,
              color: const Color(0xFF8E8E93),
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
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool isSelected;
  final VoidCallback onTap;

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
              ? <BoxShadow>[
                  BoxShadow(
                    color: backgroundColor.withValues(alpha: 0.36),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            if (isSelected) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.white,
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 18),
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
            color: Color(0xFF6C4CF1),
          ),
        ),
      ),
    );
  }
}
