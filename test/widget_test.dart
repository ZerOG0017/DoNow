import 'package:flutter_test/flutter_test.dart';
import 'package:donow/main.dart';

void main() {
  testWidgets('DoNow app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DoNowApp());

    expect(find.text('DoNow'), findsOneWidget);
  });
}