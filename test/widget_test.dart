import 'package:flutter_test/flutter_test.dart';
import 'package:customer_booking_app/app.dart';

void main() {
  testWidgets('ServeEasyApp smoke test renders without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ServeEasyApp());
    await tester.pump();
    expect(find.byType(ServeEasyApp), findsOneWidget);
  });
}
