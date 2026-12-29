import 'package:flutter_test/flutter_test.dart';

import 'package:darva_mobile/main.dart';

void main() {
  testWidgets('Darva app shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const DarvaApp());
    expect(find.textContaining('دارفا'), findsWidgets);
  });
}
