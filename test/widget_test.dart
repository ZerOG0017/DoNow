import 'package:flutter_test/flutter_test.dart';
import 'package:donow/main.dart';

void main() {
  testWidgets('DoNow welcome screen test', (WidgetTester tester) async {
    await tester.pumpWidget(const DoNowApp());

    expect(find.text('DoNow'), findsOneWidget);
    expect(find.text("Let's Start"), findsOneWidget);
  });
}