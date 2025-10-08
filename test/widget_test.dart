// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:autoaid/main.dart';

void main() {
  testWidgets('Start screen navigates to Login screen', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const AutoAidApp());

    // Verify Start Screen contents
    expect(find.text('Real-Time Roadside Assistance'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);

    // Navigate to Login
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    // Verify Login Screen
    expect(find.text('Log in'), findsOneWidget);
  });
}
