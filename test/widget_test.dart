import 'package:flutter_test/flutter_test.dart';
import 'package:toolbox_app/main.dart';

void main() {
  testWidgets('Toolbox App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ToolboxApp());
    expect(find.text('Toolbox App'), findsWidgets);
  });
}
