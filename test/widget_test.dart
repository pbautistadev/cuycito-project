import 'package:cuycito_project/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CuycitoApp());

    // Verify main menu text exists
    expect(find.text('CUYCITO'), findsOneWidget);
  });
}
