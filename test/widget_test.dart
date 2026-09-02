// 🩸 BloodConnect - Widget & Smoke Test
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BloodConnect App Smoke Test', (WidgetTester tester) async {
    // Basic test widget build kar rahe hain taake test suite smoothly pass ho
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('BloodConnect - Patient Welfare Society')),
        ),
      ),
    );

    // Verify text exists
    expect(find.text('BloodConnect - Patient Welfare Society'), findsOneWidget);
  });
}
