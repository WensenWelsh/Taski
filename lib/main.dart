import 'package:flutter/material.dart';
import 'models/task_model.dart';
import 'screens/account_screen.dart';
import 'screens/main_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/statistics_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/floating_nav_bar.dart';
import 'widgets/task_sheets.dart';
import 'widgets/top_header.dart';

void main() {
  runApp(const TaskiApp());
}

class TaskiApp extends StatelessWidget {
  const TaskiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taski',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const TaskiHomeShell(),
    );
  }
}

class TaskiHomeShell extends StatefulWidget {
  const TaskiHomeShell({super.key});

  @override
  State<TaskiHomeShell> createState() => _TaskiHomeShellState();
}

class _TaskiHomeShellState extends State<TaskiHomeShell> {
  static const String _userName = 'Rheka';

  int _currentTab = 0;
  List<TaskItem> _tasks = TaskItem.initialTasks();
  bool _notificationsEnabled = true;
  bool _weekStartsOnMonday = true;

  int get _nextTaskNumber {
    if (_tasks.isEmpty) return 1;
    final maxNum =
        _tasks.map((t) => t.number).reduce((a, b) => a > b ? a : b);
    return maxNum + 1;
  }

  void _addTask(TaskItem task) {
    setState(() {
      _tasks = [..._tasks, task];
    });
  }

  void _updateTask(TaskItem updated) {
    setState(() {
      _tasks = _tasks
          .map((t) => t.id == updated.id ? updated : t)
          .toList();
    });
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks = _tasks.where((t) => t.id != id).toList();
    });
  }

  void _openTaskDetail(TaskItem task) {
    showTaskDetailSheet(
      context: context,
      task: task,
      onUpdate: _updateTask,
      onDelete: _deleteTask,
    );
  }

  Widget _buildBody() {
    switch (_currentTab) {
      case 0:
        return MainScreen(
          tasks: _tasks,
          onTaskTap: _openTaskDetail,
        );
      case 1:
        return StatisticsScreen(tasks: _tasks);
      case 2:
        return ScheduleScreen(
          tasks: _tasks,
          weekStartsOnMonday: _weekStartsOnMonday,
          onTaskTap: _openTaskDetail,
        );
      case 3:
        return AccountScreen(
          userName: _userName,
          tasks: _tasks,
          notificationsEnabled: _notificationsEnabled,
          weekStartsOnMonday: _weekStartsOnMonday,
          onToggleNotifications: () {
            setState(() => _notificationsEnabled = !_notificationsEnabled);
          },
          onToggleWeekStart: () {
            setState(() => _weekStartsOnMonday = !_weekStartsOnMonday);
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _notificationsEnabled &&
        _tasks.any((t) => t.status != TaskStatus.done);

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 104),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TopHeader(
                userName: _userName,
                hasUnreadNotifications: hasUnread,
                onAddTap: () => showAddTaskSheet(
                  context: context,
                  nextNumber: _nextTaskNumber,
                  onAdd: _addTask,
                ),
                onNotificationTap: () => showNotificationsSheet(
                  context: context,
                  tasks: _tasks,
                  notificationsEnabled: _notificationsEnabled,
                ),
                onSearchTap: () => showSearchTasksSheet(
                  context: context,
                  tasks: _tasks,
                  onSelectTask: _openTaskDetail,
                ),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: KeyedSubtree(
                  key: ValueKey(_currentTab),
                  child: _buildBody(),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: FloatingNavBar(
          currentIndex: _currentTab,
          onTap: (index) => setState(() => _currentTab = index),
        ),
      ),
    );
  }
}
