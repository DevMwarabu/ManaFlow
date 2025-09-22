// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:manaflow_app/main.dart';

void main() {
  testWidgets("ManaFlow shows Today's Meal button", (WidgetTester tester) async {
    await tester.pumpWidget(const ManaFlowApp());

    // Verify button exists
    expect(find.text("Today's Meal"), findsOneWidget);

    // Tap the button (no network in test, just ensure no crash on tap scheduling)
    await tester.tap(find.text("Today's Meal"));
    await tester.pump();
  });
}
