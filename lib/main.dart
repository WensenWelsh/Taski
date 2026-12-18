import 'package:flutter/material.dart';
import 'models/task_model.dart';
import 'screens/account_screen.dart';
import 'screens/main_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/statistics_screen.dart';
import 'theme/app_theme.dart';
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
  final List<TaskItem> _tasks = TaskItem.initialTasks();
  bool _notificationsEnabled = true;
  bool _weekStartsOnMonday = true;

  Widget _buildBody() {
    switch (_currentTab) {
      case 0:
        return MainScreen(
          tasks: _tasks,
          onTaskTap: (_) {},
        );
      case 1:
        return StatisticsScreen(tasks: _tasks);
      case 2:
        return ScheduleScreen(
          tasks: _tasks,
          weekStartsOnMonday: _weekStartsOnMonday,
          onTaskTap: (_) {},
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
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 104),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TopHeader(userName: _userName),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final offsetAnimation = Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: offsetAnimation,
                      child: child,
                    ),
                  );
                },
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
