import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wageproof/main.dart';
import 'package:wageproof/widgets/big_button.dart';
import 'package:material_ui/material_ui.dart';

Future<SharedPreferences> start(WidgetTester tester, [String? code]) async {
  SharedPreferences.setMockInitialValues(
    code == null ? {} : {'language': code},
  );
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(WageProofApp(prefs: prefs));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('first launch saves the chosen language', (tester) async {
    final prefs = await start(tester);
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();

    expect(prefs.getString('language'), 'ta');
    expect(find.text('வேலையைச் சேர்'), findsOneWidget);
  });

  testWidgets('saved language opens Home directly', (tester) async {
    await start(tester, 'hi');
    expect(find.text('काम जोड़ें'), findsOneWidget);
  });

  for (final code in [null, 'en', 'ta', 'hi']) {
    testWidgets('200% text fits, language: $code', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await start(tester, code); // an overflow fails the test
      expect(
        tester.getSize(find.byType(BigButton).first).height,
        greaterThanOrEqualTo(48),
      );
    });
  }
}