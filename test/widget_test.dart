import 'package:calorie_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adds a food and updates the calorie total', (tester) async {
    await tester.pumpWidget(const CalorieTrackerApp());

    expect(find.text('0 / 2000 calories'), findsOneWidget);
    await tester.tap(find.text('Add food'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Food name'),
      'Apple',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Calories'), '95');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('95 / 2000 calories'), findsOneWidget);
    expect(find.text('1905 calories remaining'), findsOneWidget);
  });
}
