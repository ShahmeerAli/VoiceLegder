import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:voiceledger/app/app.dart';
import 'package:voiceledger/app/theme/app_theme.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Locale? locale,
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(const ProviderScope(child: VoiceLedgerApp()));
  await tester.pumpAndSettle();
}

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

  testWidgets('large system text does not overflow', (tester) async {
    await pumpApp(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(find.text('Tap to speak'), findsOneWidget);
  });
}
