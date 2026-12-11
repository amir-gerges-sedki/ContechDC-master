import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:contech_dc_flutter/di/injection_container.dart';
import 'package:contech_dc_flutter/main.dart';

void main() {
  testWidgets('Contech DC App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await ServiceLocator.init();

    await tester.pumpWidget(const ContechApp());
    await tester.pumpAndSettle();

    // Verify login screen renders with title
    expect(find.text('Welcome to Contech DC'), findsOneWidget);
  });
}
