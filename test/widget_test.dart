import 'package:flutter_test/flutter_test.dart';
import 'package:zinex/main.dart';

void main() {
  testWidgets('Zinex boots cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const ZinexApp());
    expect(find.text('Zinex'), findsOneWidget);
  });
}
