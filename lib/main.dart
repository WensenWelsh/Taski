import 'package:material_ui/material_ui.dart';

import 'core/services/local_auth_service.dart';
import 'core/services/notification_sound_controller.dart';
import 'core/theme/app_palette.dart';
import 'models/task_model.dart';
import 'screens/account_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/opening_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/task_form_sheet.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_entrance.dart';
import 'widgets/floating_nav_bar.dart';
import 'widgets/neu_components.dart';
import 'widgets/top_header.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalAuthService.instance.initialize();
  runApp(const TaskiApp());
}

class TaskiApp extends StatelessWidget {
  const TaskiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
      valueListenable: ThemeController.instance,
      builder: (BuildContext context, AppPalette palette, _) {
        final LocalAccount? user = LocalAuthService.instance.currentUser;
        return MaterialApp(
          title: 'Taski',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildTheme(palette),
          home: user != null
              ? TaskiHomeShell(userName: user.username)
              : const OpeningScreen(),
          routes: <String, WidgetBuilder>{
            OpeningScreen.routeName: (_) => const OpeningScreen(),
            LoginScreen.routeName: (_) => const LoginScreen(),
            RegisterScreen.routeName: (_) => const RegisterScreen(),
            // Route guard: never allow entering TaskiHomeShell before login.
            TaskiHomeShell.routeName: (_) {
              final LocalAccount? active = LocalAuthService.instance.currentUser;
              if (active == null) {
                return const LoginScreen();
              }
              return TaskiHomeShell(userName: active.username);
            },
          },
        );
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
  late List<TaskItem> _tasks;
  late Set<String> _readNotificationIds;

  @override
  void initState() {
    super.initState();
    if (LocalAuthService.instance.isLoggedIn) {
      _tasks = LocalAuthService.instance.currentTasks;
      _readNotificationIds = LocalAuthService.instance.currentReadIds;
    } else {
      // Fallback sample data only for isolated widget previews/tests.
      _tasks = TaskItem.initialTasks();
      _readNotificationIds = <String>{};
    }
  }

  void _persistTasks() {
    if (LocalAuthService.instance.isLoggedIn) {
      LocalAuthService.instance.saveTasks(_tasks, _readNotificationIds);
    }
  }

  bool get _weekStartsOnMonday => LocalAuthService.instance.weekStartsOnMonday;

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
          onOpenSettings: () {
            Navigator.of(context).pop();
            _openSettings();
          },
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
      setState(() {
        _tasks.add(result.task!);
        _persistTasks();
      });
    }
  }

  Future<void> _openEditTask(TaskItem task) async {
    final TaskFormResult? result = await Navigator.of(context).push<TaskFormResult>(
      TaskiPageRoute<TaskFormResult>(
        builder: (_) => TaskFormScreen(
          userName: _displayName,
          existingTask: task,
          onOpenSettings: () {
            Navigator.of(context).pop();
            _openSettings();
          },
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
      _persistTasks();
    });
  }

  Future<void> _handleLogout() async {
    await LocalAuthService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      TaskiPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _openSettings() {
    Navigator.of(context).push<void>(
      TaskiPageRoute<void>(
        builder: (_) => SettingsScreen(
          userName: _displayName,
          onOpenAdd: () {
            Navigator.of(context).pop();
            _openAddTask();
          },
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
              _persistTasks();
            });
          },
          onMarkRead: (String id) {
            setState(() {
              _readNotificationIds.add(id);
              _persistTasks();
            });
          },
          onTaskTap: _openEditTask,
          onOpenSettings: () {
            Navigator.of(context).pop();
            _openSettings();
          },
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
          onOpenSettings: () {
            Navigator.of(context).pop();
            _openSettings();
          },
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
        return ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            NotificationSoundController.instance,
            LocalAuthService.instance,
          ]),
          builder: (BuildContext context, _) {
            final bool enabled =
                NotificationSoundController.instance.masterEnabled;
            return AccountScreen(
              userName: _displayName,
              tasks: _tasks,
              notificationsEnabled: enabled,
              weekStartsOnMonday: _weekStartsOnMonday,
              onToggleNotifications: () {
                NotificationSoundController.instance
                    .setMasterEnabled(!enabled);
              },
              onToggleWeekStart: () {
                LocalAuthService.instance
                    .setWeekStartsOnMonday(!_weekStartsOnMonday);
              },
              onLogout: _handleLogout,
            );
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      extendBody: true,
      body: NeuBackdrop(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TopHeader(
                      userName: _displayName,
                      onSettingsTap: _openSettings,
                      onAddTap: _openAddTask,
                      onNotificationTap: _openNotifications,
                      onSearchTap: _openSearch,
                    ),
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutQuart,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (
                        Widget? currentChild,
                        List<Widget> previousChildren,
                      ) {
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
