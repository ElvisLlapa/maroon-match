import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maroon_match/screens/welcome_screen.dart';

void main() {
  testWidgets('Maroon Match welcome screen displays correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));

    expect(find.text('Maroon Match'), findsOneWidget);
  });
}
