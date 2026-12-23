import 'package:material_ui/material_ui.dart';

import 'models/task_model.dart';
import 'screens/account_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/opening_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/search_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/task_form_sheet.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_entrance.dart';
import 'widgets/floating_nav_bar.dart';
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
      home: const OpeningScreen(),
      routes: <String, WidgetBuilder>{
        OpeningScreen.routeName: (_) => const OpeningScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        TaskiHomeShell.routeName: (_) => const TaskiHomeShell(),
      },
    );
  }
}

class TaskiHomeShell extends StatefulWidget {
  const TaskiHomeShell({
    super.key,
    this.userName = 'Rheka',
  });

  static const String routeName = '/home';

  final String userName;

  @override
  State<TaskiHomeShell> createState() => _TaskiHomeShellState();
}

class _TaskiHomeShellState extends State<TaskiHomeShell> {
  int _currentTab = 0;
  int _previousTab = 0;
  final List<TaskItem> _tasks = TaskItem.initialTasks();
  final Set<String> _readNotificationIds = <String>{};
  bool _notificationsEnabled = true;
  bool _weekStartsOnMonday = true;

  void _selectTab(int index) {
    if (index == _currentTab) return;
    setState(() {
      _previousTab = _currentTab;
      _currentTab = index;
    });
  }

  String get _displayName {
    final String trimmed = widget.userName.trim();
    return trimmed.isEmpty ? 'Rheka' : trimmed;
  }

  int get _nextTaskNumber {
    if (_tasks.isEmpty) return 1;
    final int maxNum = _tasks
        .map((TaskItem t) => t.number)
        .reduce((int a, int b) => a > b ? a : b);
    return maxNum + 1;
  }

  Future<void> _openAddTask() async {
    final TaskFormResult? result = await Navigator.of(context).push<TaskFormResult>(
      TaskiPageRoute<TaskFormResult>(
        builder: (_) => TaskFormScreen(
          userName: _displayName,
          nextNumber: _nextTaskNumber,
          onOpenNotifications: () {
            Navigator.of(context).pop();
            _openNotifications();
          },
          onOpenSearch: () {
            Navigator.of(context).pop();
            _openSearch();
          },
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.type == TaskFormResultType.save && result.task != null) {
      setState(() => _tasks.add(result.task!));
    }
  }

  Future<void> _openEditTask(TaskItem task) async {
    final TaskFormResult? result = await Navigator.of(context).push<TaskFormResult>(
      TaskiPageRoute<TaskFormResult>(
        builder: (_) => TaskFormScreen(
          userName: _displayName,
          existingTask: task,
          onOpenNotifications: () {
            Navigator.of(context).pop();
            _openNotifications();
          },
          onOpenSearch: () {
            Navigator.of(context).pop();
            _openSearch();
          },
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (result.type == TaskFormResultType.remove) {
        _tasks.removeWhere((TaskItem t) => t.id == task.id);
        _readNotificationIds.remove(task.id);
      } else if (result.type == TaskFormResultType.save &&
          result.task != null) {
        final int idx = _tasks.indexWhere((TaskItem t) => t.id == task.id);
        if (idx != -1) {
          _tasks[idx] = result.task!;
        }
      }
    });
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      TaskiPageRoute<void>(
        builder: (_) => NotificationScreen(
          userName: _displayName,
          tasks: List<TaskItem>.from(_tasks),
          readIds: _readNotificationIds,
          onMarkAllRead: () {
            setState(() {
              _readNotificationIds.addAll(_tasks.map((TaskItem t) => t.id));
            });
          },
          onMarkRead: (String id) {
            setState(() => _readNotificationIds.add(id));
          },
          onTaskTap: _openEditTask,
          onOpenAdd: () {
            Navigator.of(context).pop();
            _openAddTask();
          },
          onOpenSearch: () {
            Navigator.of(context).pop();
            _openSearch();
          },
        ),
      ),
    );
  }

  void _openSearch() {
    Navigator.of(context).push<void>(
      TaskiPageRoute<void>(
        builder: (_) => SearchScreen(
          userName: _displayName,
          tasks: List<TaskItem>.from(_tasks),
          onTaskTap: _openEditTask,
          onOpenAdd: () {
            Navigator.of(context).pop();
            _openAddTask();
          },
          onOpenNotifications: () {
            Navigator.of(context).pop();
            _openNotifications();
          },
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentTab) {
      case 0:
        return MainScreen(
          tasks: _tasks,
          onTaskTap: _openEditTask,
        );
      case 1:
        return StatisticsScreen(tasks: _tasks);
      case 2:
        return ScheduleScreen(
          tasks: _tasks,
          weekStartsOnMonday: _weekStartsOnMonday,
          onTaskTap: _openEditTask,
        );
      case 3:
        return AccountScreen(
          userName: _displayName,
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
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 104),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TopHeader(
                userName: _displayName,
                onAddTap: _openAddTask,
                onNotificationTap: _openNotifications,
                onSearchTap: _openSearch,
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutQuart,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder:
                    (Widget? currentChild, List<Widget> previousChildren) {
                  return Stack(
                    alignment: Alignment.topLeft,
                    children: <Widget>[
                      ...previousChildren,
                      ?currentChild,
                    ],
                  );
                },
                transitionBuilder:
                    (Widget child, Animation<double> animation) {
                  final bool isIncoming =
                      child.key == ValueKey<int>(_currentTab);
                  final double direction =
                      _currentTab >= _previousTab ? 1.0 : -1.0;
                  final Offset beginOffset = isIncoming
                      ? Offset(0.055 * direction, 0.0)
                      : Offset(-0.04 * direction, 0.0);

                  final Animation<Offset> offsetAnimation = Tween<Offset>(
                    begin: beginOffset,
                    end: Offset.zero,
                  ).animate(animation);
                  final Animation<double> scaleAnimation = Tween<double>(
                    begin: 0.985,
                    end: 1.0,
                  ).animate(animation);

                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: offsetAnimation,
                      child: ScaleTransition(
                        scale: scaleAnimation,
                        child: child,
                      ),
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<int>(_currentTab),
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
          onTap: _selectTab,
        ),
      ),
    );
  }
}
