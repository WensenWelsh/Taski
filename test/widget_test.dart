import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:taski/main.dart';

void main() {
  testWidgets(
    'Integrated flow: Opening -> Login -> Welcome Banner -> Main/Stats/Schedule/Account',
    (WidgetTester tester) async {
      await tester.pumpWidget(const TaskiApp());
      await tester.pump(const Duration(milliseconds: 700));

      // Tap Opening screen to move to Login.
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Login'), findsOneWidget);

      // Navigate to Register and back to Login.
      final Finder signUpLink = find.textContaining('Sign Up');
      await tester.ensureVisible(signUpLink);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(signUpLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Register'), findsOneWidget);

      final Finder signInLink = find.textContaining('Sign In');
      await tester.ensureVisible(signInLink);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(signInLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Login'), findsOneWidget);

      // Fill Login form and verify centered Welcome banner opens.
      await tester.enterText(find.byType(TextFormField).at(0), 'Cahya');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      final Finder signInButton = find.text('Sign in');
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Welcome, Cahya!'), findsOneWidget);

      // Continue to Dhaffa's TaskiHomeShell with the signed-in username.
      await tester.tap(find.text('Let’s Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Cahya'), findsOneWidget);
      expect(find.text('Task Priority'), findsOneWidget);
      expect(find.text('Object Oriented'), findsWidgets);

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
}
