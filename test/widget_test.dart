import 'package:flutter_test/flutter_test.dart';
import 'package:raipur_roots_app/main.dart';

void main() {
  testWidgets('DesiRootsApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(const DesiRootsApp());
    expect(find.byType(DesiRootsApp), findsOneWidget);
  });
}
