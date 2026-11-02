import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:voiceledger/app/theme/app_theme.dart';

import 'helpers.dart';

void main() {
  testWidgets('home screen shows totals and the mic prompt', (tester) async {
    await pumpApp(tester);

    expect(find.text('Tap to speak'), findsOneWidget);
    expect(find.text("TODAY'S SALES"), findsOneWidget);
    expect(find.text('Type instead'), findsOneWidget);
  });

  testWidgets('Urdu lays out right to left', (tester) async {
    await pumpApp(tester, locale: const Locale('ur'));

    final context = tester.element(find.text('بولنے کے لیے دبائیں'));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('dark mode uses the dark palette', (tester) async {
    await pumpApp(tester, brightness: Brightness.dark);

    final context = tester.element(find.text('Tap to speak'));
    expect(context.colors.canvas, AppColors.dark.canvas);
  });

  testWidgets('saved light mode overrides a dark phone', (tester) async {
    await pumpApp(
      tester,
      brightness: Brightness.dark,
      prefs: {'theme_mode': 'light'},
    );

    final context = tester.element(find.text('Tap to speak'));
    expect(context.colors.canvas, AppColors.light.canvas);
  });

  testWidgets('large system text does not overflow', (tester) async {
    await pumpApp(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(find.text('Tap to speak'), findsOneWidget);
  });
}
