import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang_app/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const JiZhangApp());
    expect(find.text('记账'), findsWidgets);
  });
}
