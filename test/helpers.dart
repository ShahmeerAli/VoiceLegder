import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:voiceledger/app/app.dart';
import 'package:voiceledger/app/providers.dart';

/// Starts the whole app on a typical 1080x2400 phone.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Locale? locale,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool onboarded = true,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  SharedPreferences.setMockInitialValues({'onboarded': onboarded, ...prefs});
  PackageInfo.setMockInitialValues(
    appName: 'VoiceLedger',
    packageName: 'com.pixelspushed.voiceledger',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  final shared = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(shared)],
      child: const VoiceLedgerApp(),
    ),
  );
  await tester.pumpAndSettle();
  return shared;
}
