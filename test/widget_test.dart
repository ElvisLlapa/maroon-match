import 'package:flutter_test/flutter_test.dart';
import 'package:maroon_match/main.dart';

void main() {
  testWidgets('Maroon Match welcome screen displays correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaroonMatchApp());

    expect(find.text('Maroon Match'), findsOneWidget);
    expect(
      find.text('Discover who you are. Connect with who fits.'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
  });
}