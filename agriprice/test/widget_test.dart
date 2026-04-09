import 'package:flutter_test/flutter_test.dart';
import 'package:agriprice/main.dart';

void main() {
  testWidgets('AgriPrice app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AgriPriceApp());
    // Basic smoke test - app should render without errors
    expect(find.text('AgriPrice Predictor'), findsAny);
  });
}
