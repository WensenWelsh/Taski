import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:taski/main.dart';

void main() {
  testWidgets('Opening, Login welcome banner, and Register navigation test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskiApp());
    await tester.pump(const Duration(milliseconds: 700));

    // Tap Opening screen to move to Login.
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Please Sign in to continue.'), findsOneWidget);

    // Fill Username & Password and verify centered Welcome Back banner opens.
    await tester.enterText(find.byType(TextFormField).at(0), 'Cahya');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    final Finder signInButton = find.text('Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Welcome, Cahya!'), findsOneWidget);
    expect(find.text('SIGN IN SUCCESS'), findsOneWidget);

    // Dismiss banner.
    await tester.tap(find.text('Let’s Go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Navigate from Login to Register.
    final Finder signUpLink = find.textContaining('Sign Up');
    await tester.ensureVisible(signUpLink);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(signUpLink);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Please Register to Login.'), findsOneWidget);
  });
}
