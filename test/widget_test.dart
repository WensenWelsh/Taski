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
}
