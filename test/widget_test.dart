import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aruna/app.dart';
import 'package:aruna/core/di/injection.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await initDependencies();

    await tester.pumpWidget(const App());
    await tester.pump();

    expect(find.text('Aruna'), findsOneWidget);

    // Даём таймеру splash завершиться
    await tester.pump(const Duration(seconds: 3));
  });
}
