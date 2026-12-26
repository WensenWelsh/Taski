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

  String get shortLabel {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Mid';
      case TaskPriority.low:
        return 'Low';
    }
  }

  Color get monogramBackground {
    switch (this) {
      case TaskPriority.high:
        return const Color(0x38FF7A6B);
      case TaskPriority.medium:
        return const Color(0x38FFD15C);
      case TaskPriority.low:
        return const Color(0x386FD98B);
    }
  }

  Color get monogramForeground {
    switch (this) {
      case TaskPriority.high:
        return const Color(0xFFFFA399);
      case TaskPriority.medium:
        return const Color(0xFFFFDE85);
      case TaskPriority.low:
        return const Color(0xFF9DF2B2);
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
    this.subject = '',
    required this.priority,
    required this.status,
    required this.dueDate,
    this.dueTime,
  });

  final String id;
  final int number;
  final String title;
  final String subject;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime dueDate;
  final TimeOfDay? dueTime;

  String get formattedNumber => number.toString().padLeft(2, '0');

  String get monogram {
    final List<String> words = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final String word = words.first;
      return word.length <= 3
          ? word.toUpperCase()
          : word.substring(0, 2).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  String get formattedDueDate {
    const List<String> months = <String>[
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

  String get formattedSlashDate {
    final String day = dueDate.day.toString().padLeft(2, '0');
    final String month = dueDate.month.toString().padLeft(2, '0');
    return '$day/$month/${dueDate.year}';
  }

  String get formattedDueTime {
    final TimeOfDay? time = dueTime;
    if (time == null) return '';
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String deadlineSummary({DateTime? referenceDate}) {
    const List<String> months = <String>[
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
    final DateTime now = referenceDate ?? DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final int diff = target.difference(today).inDays;
    final String shortDate = '${dueDate.day} ${months[dueDate.month - 1]}';
    final String timeSuffix =
        dueTime == null ? '' : ' • $formattedDueTime';

    if (diff < 0) {
      final int overdue = diff.abs();
      return 'Overdue by $overdue ${overdue == 1 ? 'day' : 'days'} ($shortDate)$timeSuffix';
    }
    if (diff == 0) {
      return 'Due today ($shortDate)$timeSuffix';
    }
    if (diff == 1) {
      return 'Deadline tomorrow ($shortDate)$timeSuffix';
    }
    return 'Deadline in $diff days ($shortDate)$timeSuffix';
  }

  TaskItem copyWith({
    String? id,
    int? number,
    String? title,
    String? subject,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDate,
    TimeOfDay? dueTime,
    bool clearDueTime = false,
  }) {
    return TaskItem(
      id: id ?? this.id,
      number: number ?? this.number,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      dueTime: clearDueTime ? null : (dueTime ?? this.dueTime),
    );
  }

  static List<TaskItem> initialTasks() {
    return <TaskItem>[
      TaskItem(
        id: '1',
        number: 1,
        title: 'Object Oriented',
        subject: 'Computer Science',
        priority: TaskPriority.high,
        status: TaskStatus.process,
        dueDate: DateTime(2026, 11, 10),
        dueTime: const TimeOfDay(hour: 10, minute: 0),
      ),
      TaskItem(
        id: '2',
        number: 2,
        title: 'Software Engineer',
        subject: 'Computer Science',
        priority: TaskPriority.medium,
        status: TaskStatus.undone,
        dueDate: DateTime(2026, 11, 12),
        dueTime: const TimeOfDay(hour: 14, minute: 30),
      ),
      TaskItem(
        id: '3',
        number: 3,
        title: 'HCI',
        subject: 'Interaction Design',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        dueDate: DateTime(2026, 11, 14),
        dueTime: const TimeOfDay(hour: 9, minute: 0),
      ),
      TaskItem(
        id: '4',
        number: 4,
        title: 'Database',
        subject: 'Information Systems',
        priority: TaskPriority.high,
        status: TaskStatus.process,
        dueDate: DateTime(2026, 11, 16),
        dueTime: const TimeOfDay(hour: 16, minute: 0),
      ),
    ];
  }
}
