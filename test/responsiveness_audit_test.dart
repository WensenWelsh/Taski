import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taski/core/constants/app_assets.dart';
import 'package:taski/main.dart';
import 'package:taski/models/task_model.dart';
import 'package:taski/screens/about_screen.dart';
import 'package:taski/screens/account_screen.dart';
import 'package:taski/screens/auth/login_screen.dart';
import 'package:taski/screens/auth/opening_screen.dart';
import 'package:taski/screens/auth/register_screen.dart';
import 'package:taski/screens/main_screen.dart';
import 'package:taski/screens/notification_screen.dart';
import 'package:taski/screens/notification_settings_screen.dart';
import 'package:taski/screens/schedule_screen.dart';
import 'package:taski/screens/search_screen.dart';
import 'package:taski/screens/settings_screen.dart';
import 'package:taski/screens/appearance_screen.dart';
import 'package:taski/screens/statistics_screen.dart';
import 'package:taski/screens/task_form_sheet.dart';
import 'package:taski/theme/app_theme.dart';
import 'package:taski/widgets/neu_components.dart';
import 'package:taski/widgets/remove_task_dialog.dart';
import 'package:taski/widgets/welcome_banner_dialog.dart';

class _DeviceSpec {
  const _DeviceSpec({
    required this.name,
    required this.size,
    this.padding = EdgeInsets.zero,
    this.textScale = 1.0,
  });

  final String name;
  final Size size;
  final EdgeInsets padding;
  final double textScale;
}

const List<_DeviceSpec> _devices = <_DeviceSpec>[
  _DeviceSpec(
    name: 'Android Compact 320x640',
    size: Size(320, 640),
    padding: EdgeInsets.only(top: 24),
  ),
  _DeviceSpec(
    name: 'Android Entry 360x740',
    size: Size(360, 740),
    padding: EdgeInsets.only(top: 28, bottom: 16),
  ),
  _DeviceSpec(
    name: 'iPhone SE 375x667',
    size: Size(375, 667),
    padding: EdgeInsets.only(top: 20),
  ),
  _DeviceSpec(
    name: 'iPhone 15 Pro 393x852',
    size: Size(393, 852),
    padding: EdgeInsets.only(top: 59, bottom: 34),
  ),
  _DeviceSpec(
    name: 'Android Pixel 8 412x915',
    size: Size(412, 915),
    padding: EdgeInsets.only(top: 32, bottom: 24),
  ),
  _DeviceSpec(
    name: 'iPhone 15 Pro Max 430x932',
    size: Size(430, 932),
    padding: EdgeInsets.only(top: 59, bottom: 34),
  ),
  _DeviceSpec(
    name: 'Phone Landscape 844x390',
    size: Size(844, 390),
    padding: EdgeInsets.only(left: 47, right: 47, bottom: 21),
  ),
  _DeviceSpec(
    name: 'iPad Mini 768x1024',
    size: Size(768, 1024),
    padding: EdgeInsets.only(top: 24, bottom: 20),
  ),
  _DeviceSpec(
    name: 'iPad Air 820x1180',
    size: Size(820, 1180),
    padding: EdgeInsets.only(top: 24, bottom: 20),
  ),
  _DeviceSpec(
    name: 'iPad Landscape 1024x768',
    size: Size(1024, 768),
    padding: EdgeInsets.only(top: 24, bottom: 20),
  ),
  _DeviceSpec(
    name: 'iPhone SE 375x667 (Text 1.3x)',
    size: Size(375, 667),
    padding: EdgeInsets.only(top: 20),
    textScale: 1.3,
  ),
];

Widget _wrapScreen(_DeviceSpec spec, Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    debugShowCheckedModeBanner: false,
    builder: (BuildContext context, Widget? appChild) {
      final MediaQueryData base = MediaQuery.of(context);
      return MediaQuery(
        data: base.copyWith(
          size: spec.size,
          padding: spec.padding,
          viewPadding: spec.padding,
          textScaler: TextScaler.linear(spec.textScale),
        ),
        child: appChild!,
      );
    },
    home: child,
  );
}

Widget _wrapTabScreen(_DeviceSpec spec, Widget tabChild) {
  return _wrapScreen(
    spec,
    Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
          child: tabChild,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Multi-device responsiveness audit matrix',
      (WidgetTester tester) async {
    final List<TaskItem> sampleTasks = TaskItem.initialTasks();
    final List<String> findings = <String>[];
    final List<String> metrics = <String>[];

    final void Function(FlutterErrorDetails)? originalOnError =
        FlutterError.onError;

    try {
      for (final _DeviceSpec spec in _devices) {
        await tester.binding.setSurfaceSize(spec.size);
        tester.view.physicalSize = spec.size;
        tester.view.devicePixelRatio = 1.0;

        final Map<String, Widget> screens = <String, Widget>{
          'Opening': _wrapScreen(spec, const OpeningScreen()),
          'Login': _wrapScreen(spec, const LoginScreen()),
          'Register': _wrapScreen(spec, const RegisterScreen()),
          'WelcomeSplash': _wrapScreen(
            spec,
            WelcomeSplashScreen(
              badgeText: 'SIGN IN SUCCESS',
              title: 'Welcome, Cahya!',
              subtitle: 'Ready to organize your tasks today?',
              buttonLabel: 'Let’s Go',
              mascotAsset: AppAssets.mascotOpening,
              summaryItems: const <WelcomeSummaryItem>[
                WelcomeSummaryItem(
                  icon: Icons.check_circle_outline_rounded,
                  label: '3 active tasks',
                  dotColor: AppColors.lowPriority,
                ),
                WelcomeSummaryItem(
                  icon: Icons.priority_high_rounded,
                  label: '2 High priority',
                  dotColor: AppColors.highPriority,
                ),
              ],
              onContinue: () {},
            ),
          ),
          'HomeShell(Main)': _wrapScreen(
            spec,
            const TaskiHomeShell(userName: 'Cahya Ramadhan'),
          ),
          'Statistics': _wrapTabScreen(
            spec,
            StatisticsScreen(tasks: sampleTasks),
          ),
          'Schedule': _wrapTabScreen(
            spec,
            ScheduleScreen(
              tasks: sampleTasks,
              weekStartsOnMonday: true,
              onTaskTap: (_) {},
            ),
          ),
          'Account': _wrapTabScreen(
            spec,
            AccountScreen(
              userName: 'Cahya Ramadhan',
              tasks: sampleTasks,
              notificationsEnabled: true,
              weekStartsOnMonday: true,
              onToggleNotifications: () {},
              onToggleWeekStart: () {},
              onLogout: () {},
            ),
          ),
          'AddTask': _wrapScreen(
            spec,
            const TaskFormScreen(userName: 'Cahya Ramadhan', nextNumber: 5),
          ),
          'EditTask': _wrapScreen(
            spec,
            TaskFormScreen(
              userName: 'Cahya Ramadhan',
              existingTask: sampleTasks.first,
            ),
          ),
          'Notification': _wrapScreen(
            spec,
            NotificationScreen(
              userName: 'Cahya Ramadhan',
              tasks: sampleTasks,
              readIds: const <String>{},
              onMarkAllRead: () {},
              onMarkRead: (_) {},
              onTaskTap: (_) {},
            ),
          ),
          'Search': _wrapScreen(
            spec,
            SearchScreen(
              userName: 'Cahya Ramadhan',
              tasks: sampleTasks,
              onTaskTap: (_) {},
            ),
          ),
          'Settings': _wrapScreen(
            spec,
            const SettingsScreen(userName: 'Cahya Ramadhan'),
          ),
          'Appearance': _wrapScreen(
            spec,
            const AppearanceScreen(userName: 'Cahya Ramadhan'),
          ),
          'NotificationSettings': _wrapScreen(
            spec,
            const NotificationSettingsScreen(userName: 'Cahya Ramadhan'),
          ),
          'About': _wrapScreen(
            spec,
            const AboutScreen(userName: 'Cahya Ramadhan'),
          ),
        };

        for (final MapEntry<String, Widget> entry in screens.entries) {
          final List<String> errors = <String>[];
          FlutterError.onError = (FlutterErrorDetails details) {
            final String full = details.toString();
            final String msg = details.exceptionAsString().split('\n').first;
            final RegExp locRegex = RegExp(r'file:///[^\n]+');
            final Match? loc = locRegex.firstMatch(full);
            final String creator = RegExp(r'The overflowing RenderFlex has an orientation of [^\n]+|The relevant error-causing widget was:\s*\n\s*([^\n]+)').firstMatch(full)?.group(1)?.trim() ?? '';
            errors.add('$msg${creator.isNotEmpty ? ' | widget=$creator' : ''}${loc != null ? ' | ${loc.group(0)}' : ''}');
          };

          await tester.pumpWidget(entry.value);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));

          // Also collect concrete geometry warnings for key screens.
          if (entry.key == 'Opening') {
            final Finder logoFinder = find.byWidgetPredicate(
              (Widget w) => w is Image && w.width == 341,
            );
            final Finder sheetFinder = find.byType(NeuPanel);
            if (logoFinder.evaluate().isNotEmpty) {
              final Rect rect = tester.getRect(logoFinder);
              if (rect.left < -0.5 || rect.right > spec.size.width + 0.5) {
                metrics.add(
                  '[GEOM] ${spec.name} | Opening logo rect=$rect exceeds viewport width=${spec.size.width}',
                );
              }
              if (sheetFinder.evaluate().isNotEmpty) {
                final Rect sheetRect = tester.getRect(sheetFinder.last);
                if (rect.bottom > sheetRect.top + 0.5) {
                  metrics.add(
                    '[GEOM] ${spec.name} | Opening logo bottom=${rect.bottom.toStringAsFixed(1)} overlaps sheet top=${sheetRect.top.toStringAsFixed(1)}',
                  );
                }
              }
            }
          }

          if (entry.key == 'HomeShell(Main)') {
            final Finder gridFinder = find.byType(GridView);
            if (gridFinder.evaluate().isNotEmpty) {
              final Finder firstCard = find.descendant(
                of: gridFinder.first,
                matching: find.byType(ClipPath),
              );
              if (firstCard.evaluate().isNotEmpty) {
                final Size cardSize = tester.getSize(firstCard.first);
                if (cardSize.width > 260) {
                  metrics.add(
                    '[UX] ${spec.name} | Main task card oversized: ${cardSize.width.toStringAsFixed(0)}x${cardSize.height.toStringAsFixed(0)} px',
                  );
                } else if (cardSize.width < 128) {
                  metrics.add(
                    '[UX] ${spec.name} | Main task card cramped: ${cardSize.width.toStringAsFixed(0)}x${cardSize.height.toStringAsFixed(0)} px',
                  );
                }
              }
            }
            // Check Filter Bar label wrapping / tight fit
            final Finder allFinder = find.text('All');
            final Finder undoneFinder = find.text('Undone');
            final Finder processFinder = find.text('Process');
            if (undoneFinder.evaluate().isNotEmpty &&
                processFinder.evaluate().isNotEmpty) {
              final Size undoneSize = tester.getSize(undoneFinder.first);
              final Size processSize = tester.getSize(processFinder.first);
              if (undoneSize.height > 24 || processSize.height > 24) {
                metrics.add(
                  '[UX] ${spec.name} | FilterBar text wrapped: Undone h=${undoneSize.height.toStringAsFixed(1)}, Process h=${processSize.height.toStringAsFixed(1)}',
                );
              }
            }
            if (allFinder.evaluate().isNotEmpty) {
              final Rect navRect = tester.getRect(find.byType(MainScreen));
              if (navRect.width > 761) {
                metrics.add(
                  '[UX] ${spec.name} | Main content stretched full width=${navRect.width.toStringAsFixed(0)} px (>760)',
                );
              }
            }
          }

          if (entry.key == 'Login' || entry.key == 'Register') {
            final Finder btnFinder = find.byType(ElevatedButton);
            if (btnFinder.evaluate().isNotEmpty) {
              final Rect btnRect = tester.getRect(btnFinder.first);
              if (btnRect.width > 560) {
                metrics.add(
                  '[UX] ${spec.name} | ${entry.key} CTA button stretched width=${btnRect.width.toStringAsFixed(0)} px',
                );
              }
            }
            final Finder mascotFinder = find.byWidgetPredicate(
              (Widget w) => w is Image && (w.width == 175 || w.width == 174),
            );
            if (mascotFinder.evaluate().isNotEmpty) {
              final Rect mRect = tester.getRect(mascotFinder.first);
              if (mRect.top < spec.padding.top) {
                metrics.add(
                  '[GEOM] ${spec.name} | ${entry.key} mascot top=${mRect.top.toStringAsFixed(1)} clips under status bar/top (${spec.padding.top})',
                );
              }
            }
          }

          // Check RemoveTaskDialog inside a fresh shell
          if (entry.key == 'EditTask') {
            final Finder removeBtn = find.text('Remove');
            if (removeBtn.evaluate().isNotEmpty) {
              await tester.ensureVisible(removeBtn);
              await tester.tap(removeBtn);
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 350));
              if (find.text('Remove this task?').evaluate().isNotEmpty) {
                final Finder dlgPanel = find.descendant(
                  of: find.byType(Dialog).first,
                  matching: find.byType(NeuPanel),
                );
                if (dlgPanel.evaluate().isNotEmpty) {
                  final Rect dRect = tester.getRect(dlgPanel.first);
                  if (dRect.width > 421) {
                    metrics.add(
                      '[UX] ${spec.name} | RemoveDialog panel stretched width=${dRect.width.toStringAsFixed(0)} px',
                    );
                  }
                }
                await tester.tap(find.text('Cancel'));
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 300));
              }
            }
          }

          if (errors.isNotEmpty) {
            final Set<String> unique = errors.toSet();
            for (final String err in unique) {
              findings.add('[ERROR] ${spec.name} | ${entry.key} -> $err');
            }
          }
        }
      }

      // Also test MainScreen empty / filter overflow check on 320px
      await tester.binding.setSurfaceSize(const Size(320, 640));
      tester.view.physicalSize = const Size(320, 640);
      FlutterError.onError = (FlutterErrorDetails details) {
        findings.add('[ERROR] Android Compact 320x640 | RemoveDialogStandalone -> ${details.exceptionAsString().split('\n').first}');
      };
      await tester.pumpWidget(
        _wrapScreen(
          _devices.first,
          Scaffold(
            body: Builder(
              builder: (BuildContext ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => showRemoveTaskConfirmation(ctx),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    } finally {
      FlutterError.onError = originalOnError;
      await tester.binding.setSurfaceSize(null);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }

    // ignore: avoid_print
    print('=== AUDIT ERRORS (${findings.length}) ===');
    for (final String f in findings) {
      // ignore: avoid_print
      print(f);
    }
    // ignore: avoid_print
    print('=== AUDIT GEOMETRY & UX (${metrics.length}) ===');
    for (final String m in metrics) {
      // ignore: avoid_print
      print(m);
    }
  });
}
