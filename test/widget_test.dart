import 'package:flutter_test/flutter_test.dart';
import 'package:zinex/main.dart';

void main() {
  testWidgets('ZollyMax catalog loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ZollyMaxApp());
    expect(find.text('ZollyMax'), findsOneWidget);
  });
}
