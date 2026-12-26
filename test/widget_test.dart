import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taski/core/services/local_auth_service.dart';
import 'package:taski/core/services/notification_sound_controller.dart';
import 'package:taski/core/theme/app_palette.dart';
import 'package:taski/main.dart';
import 'package:taski/models/task_model.dart';

void main() {
  late Directory tempAuthDir;

  setUp(() async {
    tempAuthDir = await Directory.systemTemp.createTemp('taski_widget_auth_');
    await LocalAuthService.instance.reinitializeForTest(tempAuthDir);
  });

  tearDown(() async {
    if (tempAuthDir.existsSync()) {
      await tempAuthDir.delete(recursive: true);
    }
  });

  testWidgets(
    'Integrated flow: Opening -> Register -> Login (reject wrong, accept valid) -> Welcome -> Main/Stats/Schedule/Account',
    (WidgetTester tester) async {
      await tester.pumpWidget(const TaskiApp());
      await tester.pump(const Duration(milliseconds: 700));

      // Tap Opening screen to move to Login.
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Login'), findsOneWidget);

      // Navigate to Register and create local account Cahya.
      final Finder signUpLink = find.textContaining('Sign Up');
      await tester.ensureVisible(signUpLink);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(signUpLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Register'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Cahya');
      await tester.enterText(find.byType(TextFormField).at(1), 'cahya@gmail.com');
      await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
      await tester.enterText(find.byType(TextFormField).at(3), 'secret123');
      final Finder signUpBtn = find.text('Sign Up');
      await tester.ensureVisible(signUpBtn);
      await tester.tap(signUpBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Welcome, Cahya!'), findsOneWidget);
      await tester.tap(find.text('Go to Login'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Login'), findsOneWidget);

      // Try wrong password -> rejected, stays on Login.
      await tester.enterText(find.byType(TextFormField).at(0), 'Cahya');
      await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
      final Finder signInButton = find.text('Sign in');
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Username atau password salah'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);

      // Fill valid credentials -> enters Welcome banner.
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Welcome, Cahya!'), findsOneWidget);

      // Continue to TaskiHomeShell with the signed-in username.
      await tester.tap(find.text('Let’s Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Cahya'), findsOneWidget);
      expect(find.text('Task Priority'), findsOneWidget);
      // Newly registered account starts clean with no surprise demo tasks.
      expect(find.text('No tasks in this status'), findsOneWidget);
      expect(find.text('Object Oriented'), findsNothing);

      // Add a real task for Cahya and verify it persists in local akun folder.
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.enterText(find.byType(TextFormField).at(0), 'Skripsi BAB 1');
      final Finder saveBtn = find.text('Save');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Skripsi BAB 1'), findsWidgets);
      expect(LocalAuthService.instance.currentTasks.length, 1);

      // Switch to Statistics tab.
      await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Statistics'), findsOneWidget);

      // Switch to Schedule tab.
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Schedule'), findsOneWidget);

      // Switch to Account tab.
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Personal workspace'), findsOneWidget);
    },
  );

  testWidgets(
    'Add Task, Edit Task, Remove Confirmation, Notification, and Search flows',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TaskiHomeShell(userName: 'Rheka')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Open Add Task from header + icon.
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Add Task'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'UI Prototype');
      await tester.enterText(find.byType(TextFormField).at(1), 'Design');
      await tester.tap(find.text('High'));
      await tester.pump(const Duration(milliseconds: 200));

      final Finder saveButton = find.text('Save');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('UI Prototype'), findsWidgets);

      // Open Notification screen and mark all read.
      await tester.tap(find.byIcon(Icons.notifications_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Notification'), findsOneWidget);
      await tester.tap(find.text('Mark all read'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('All caught up'), findsOneWidget);
      await tester.tap(find.text('Back to tasks'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Open Search screen and filter by query.
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Search tasks'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Prototype');
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('1 task'), findsOneWidget);
      await tester.tap(find.text('UI Prototype').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Now on Edit Task screen -> trigger Remove Confirmation -> confirm Remove.
      expect(find.text('Edit Task'), findsOneWidget);
      final Finder removeButton = find.text('Remove');
      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Remove this task?'), findsOneWidget);
      await tester.tap(find.text('Remove').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('UI Prototype'), findsNothing);
    },
  );

  testWidgets(
    'Settings gear opens Appearance and switches app palette live',
    (WidgetTester tester) async {
      ThemeController.reset();
      await tester.pumpWidget(const TaskiApp());
      await tester.pump(const Duration(milliseconds: 500));

      // Jump straight to TaskiHomeShell for focused Settings -> Appearance check.
      await tester.pumpWidget(
        ValueListenableBuilder<AppPalette>(
          valueListenable: ThemeController.instance,
          builder: (BuildContext context, AppPalette p, _) {
            return MaterialApp(
              theme: ThemeData(
                brightness: p.isDark ? Brightness.dark : Brightness.light,
                scaffoldBackgroundColor: p.surface,
              ),
              home: const TaskiHomeShell(userName: 'Cahya'),
            );
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Open Settings via gear icon to the left of +.
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Notification Settings'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);

      // Open Appearance and tap True Pink light palette.
      await tester.tap(find.text('Appearance'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Color combinations'), findsOneWidget);

      final Finder truePink = find.text('True Pink');
      await tester.ensureVisible(truePink);
      await tester.tap(truePink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(ThemeController.current.id, 'true_pink');
      expect(ThemeController.current.surface, const Color(0xFFFFF9FA));
      expect(ThemeController.current.accent, const Color(0xFFFD1843));
      expect(ThemeController.current.isDark, isFalse);

      // Switch to Tiffany dark palette.
      final Finder tiffany = find.text('Tiffany');
      await tester.ensureVisible(tiffany);
      await tester.tap(tiffany);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(ThemeController.current.id, 'tiffany');
      expect(ThemeController.current.isDark, isTrue);

      // Reset back to default Fresh Canopy.
      final Finder resetBtn = find.text('Reset default');
      await tester.ensureVisible(resetBtn);
      await tester.tap(resetBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(ThemeController.current.id, 'fresh_canopy');
    },
  );

  testWidgets(
    'Notification Settings lets user pick alert sounds per priority',
    (WidgetTester tester) async {
      final NotificationSoundController soundCtrl =
          NotificationSoundController.instance;
      soundCtrl.resetDefaults();

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const TaskiHomeShell(userName: 'Cahya'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Open Settings -> Notification Settings.
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Notification Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Schedule priority'), findsOneWidget);
      expect(find.text('Choose alert sound'), findsOneWidget);

      // Default High is Pulse Alarm -> switch to Urgent Alert.
      expect(soundCtrl.soundFor(TaskPriority.high).id, 'pulse_alarm');
      final Finder urgent = find.text('Urgent Alert');
      await tester.ensureVisible(urgent);
      await tester.tap(urgent);
      await tester.pump();
      expect(soundCtrl.soundFor(TaskPriority.high).id, 'urgent_alert');

      // Switch tab to Medium -> choose Warm Chime.
      final Finder medTab = find.text('Medium').first;
      await tester.ensureVisible(medTab);
      await tester.tap(medTab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final Finder chime = find.text('Warm Chime');
      await tester.ensureVisible(chime);
      await tester.tap(chime);
      await tester.pump();
      expect(soundCtrl.soundFor(TaskPriority.medium).id, 'warm_chime');

      // Switch tab to Low -> choose Quick Blip.
      final Finder lowTab = find.text('Low').first;
      await tester.ensureVisible(lowTab);
      await tester.tap(lowTab);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final Finder blip = find.text('Quick Blip');
      await tester.ensureVisible(blip);
      await tester.tap(blip);
      await tester.pump();
      expect(soundCtrl.soundFor(TaskPriority.low).id, 'quick_blip');

      // Reset restores defaults.
      final Finder resetBtn = find.text('Reset');
      await tester.ensureVisible(resetBtn);
      await tester.tap(resetBtn);
      await tester.pump();
      expect(soundCtrl.soundFor(TaskPriority.high).id, 'pulse_alarm');
      expect(soundCtrl.soundFor(TaskPriority.medium).id, 'bright_bell');
      expect(soundCtrl.soundFor(TaskPriority.low).id, 'soft_pop');
    },
  );

  testWidgets(
    'About screen displays Taski info, team, and privacy dialog',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const TaskiHomeShell(userName: 'Cahya'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('About'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Smart Task & Priority Reminder'), findsOneWidget);
      expect(find.text('Meet the Team'), findsOneWidget);
      expect(find.text('Dafa'), findsOneWidget);
      expect(find.text('Rheka'), findsOneWidget);

      final Finder privacyBtn = find.text('Privacy & Data');
      await tester.ensureVisible(privacyBtn);
      await tester.tap(privacyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Got it'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  testWidgets(
    'Account Log out confirms and navigates back to Login screen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const TaskiHomeShell(userName: 'Cahya'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Go to Account tab.
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Account'), findsOneWidget);

      // Tap Log out card -> confirmation dialog appears.
      final Finder logoutTile = find.text('Log out');
      await tester.ensureVisible(logoutTile);
      await tester.tap(logoutTile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Log out of Taski?'), findsOneWidget);

      // Confirm Log out -> returns to Login screen.
      await tester.tap(find.text('Log out').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Account'), findsNothing);
    },
  );
}
