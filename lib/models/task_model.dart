import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum TaskPriority { high, medium, low }

enum TaskStatus { undone, process, done }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  String get description {
    switch (this) {
      case TaskPriority.high:
        return 'Focus on these first';
      case TaskPriority.medium:
        return 'Plan time to make progress';
      case TaskPriority.low:
        return 'Keep these on your radar';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.high:
        return AppColors.highPriority;
      case TaskPriority.medium:
        return AppColors.mediumPriority;
      case TaskPriority.low:
        return AppColors.lowPriority;
    }
  }

  Color get softColor {
    switch (this) {
      case TaskPriority.high:
        return AppColors.highPrioritySoft;
      case TaskPriority.medium:
        return AppColors.mediumPrioritySoft;
      case TaskPriority.low:
        return AppColors.lowPrioritySoft;
    }
  }

  Color get cardTextColor {
    switch (this) {
      case TaskPriority.high:
      case TaskPriority.low:
        return AppColors.textPrimary;
      case TaskPriority.medium:
        return AppColors.textPrimary;
    }
  }
}

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.undone:
        return 'Undone';
      case TaskStatus.process:
        return 'Process';
      case TaskStatus.done:
        return 'Done';
    }
  }

  String get detailLabel {
    switch (this) {
      case TaskStatus.undone:
        return 'Not started';
      case TaskStatus.process:
        return 'In progress';
      case TaskStatus.done:
        return 'Completed';
    }
  }

  TaskStatus get next {
    switch (this) {
      case TaskStatus.undone:
        return TaskStatus.process;
      case TaskStatus.process:
        return TaskStatus.done;
      case TaskStatus.done:
        return TaskStatus.undone;
    }
  }
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.number,
    required this.title,
    required this.priority,
    required this.status,
    required this.dueDate,
  });

  final String id;
  final int number;
  final String title;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime dueDate;

  String get formattedNumber => number.toString().padLeft(2, '0');

  String get formattedDueDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return 'Due ${dueDate.day} ${months[dueDate.month - 1]}';
  }

  TaskItem copyWith({
    String? id,
    int? number,
    String? title,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDate,
  }) {
    return TaskItem(
      id: id ?? this.id,
      number: number ?? this.number,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  static List<TaskItem> initialTasks() {
    return [
      TaskItem(
        id: '1',
        number: 1,
        title: 'Object Oriented',
        priority: TaskPriority.high,
        status: TaskStatus.process,
        dueDate: DateTime(2026, 11, 10),
      ),
      TaskItem(
        id: '2',
        number: 2,
        title: 'Software Engineer',
        priority: TaskPriority.medium,
        status: TaskStatus.undone,
        dueDate: DateTime(2026, 11, 12),
      ),
      TaskItem(
        id: '3',
        number: 3,
        title: 'HCI',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        dueDate: DateTime(2026, 11, 14),
      ),
      TaskItem(
        id: '4',
        number: 4,
        title: 'Database',
        priority: TaskPriority.high,
        status: TaskStatus.process,
        dueDate: DateTime(2026, 11, 16),
      ),
    ];
  }
}
