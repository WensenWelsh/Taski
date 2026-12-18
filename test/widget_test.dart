import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:taski/main.dart';

void main() {
  testWidgets('Opening to Login and Register navigation test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskiApp());

    // Tap Opening screen to move to Login.
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Please Sign in to continue.'), findsOneWidget);

    // Navigate from Login to Register.
    final Finder signUpLink = find.textContaining('Sign Up');
    await tester.ensureVisible(signUpLink);
    await tester.pumpAndSettle();
    await tester.tap(signUpLink);
    await tester.pumpAndSettle();

    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Please Register to Login.'), findsOneWidget);
  });
}
