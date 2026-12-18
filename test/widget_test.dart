import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taski/main.dart';

void main() {
  testWidgets('Taski app renders all 4 tabs and filters tasks',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TaskiApp());

    // Main screen
    expect(find.text('Rheka'), findsOneWidget);
    expect(find.text('Task Priority'), findsOneWidget);
    expect(find.text('4 tasks'), findsOneWidget);
    expect(find.text('Object Oriented'), findsWidgets);

    // Filter by Done
    await tester.tap(find.text('Done').first);
    await tester.pumpAndSettle();
    expect(find.text('1 task'), findsOneWidget);
    expect(find.text('HCI'), findsOneWidget);

    // Switch to Statistics tab
    await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('1 of 4'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);

    // Switch to Schedule tab
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);

    // Switch to Account tab
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Personal workspace'), findsOneWidget);
    expect(find.text('3 active tasks'), findsOneWidget);
  });

  testWidgets('Can add a new task from header button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TaskiApp());

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Mobile Dev');
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    expect(find.text('5 tasks'), findsOneWidget);
    expect(find.text('Mobile Dev'), findsOneWidget);
  });
}
