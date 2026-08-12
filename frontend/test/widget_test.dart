import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyapari/main.dart';

void main() {
  testWidgets('Counting screen layout and elements smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the title 'Counting' is displayed in the app bar/header
    expect(find.text('Counting'), findsWidgets);

    // Verify that "TOTAL ASSET VALUE" header is displayed
    expect(find.text('TOTAL ASSET VALUE'), findsOneWidget);

    // Verify that the initial statistics are present (e.g. ₹220 for initial sugar item and grand total)
    expect(find.text('₹220'), findsNWidgets(2));

    // Verify that "Add New Inventory Item" header is present
    expect(find.text('Add New Inventory Item'), findsOneWidget);

    // Verify that the "Save Inventory Changes" button is present
    expect(find.text('Save Inventory Changes'), findsOneWidget);
  });
}
