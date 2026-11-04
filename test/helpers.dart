import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:voiceledger/app/app.dart';
import 'package:voiceledger/app/providers.dart';
import 'package:voiceledger/data/db/app_database.dart';
import 'package:voiceledger/data/share/outbound.dart';
import 'package:voiceledger/data/speech/speech_service.dart';

/// A fresh in-memory ledger. Streams close at once, so tests leave no
/// timers behind.
AppDatabase testDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Pretends to be the phone's recognizer: "hears" [words] right away.
class FakeSpeechService implements SpeechService {
  FakeSpeechService({
    this.words = 'Sold 3 shirts at 500 each',
    this.readiness = SpeechReadiness.ready,
    this.failure,
    this.available = const [SpeechLocale('en_US', 'English (United States)')],
  });

  String words;
  SpeechReadiness readiness;
  SpeechFailure? failure;
  List<SpeechLocale> available;
  String? lastLocaleId;
  int initializeCalls = 0;

  @override
  Future<SpeechReadiness> initialize() async {
    initializeCalls++;
    return readiness;
  }

  @override
  Future<List<SpeechLocale>> locales() async => available;

  @override
  Future<void> listen({
    String? localeId,
    required void Function(String words, bool isFinal) onWords,
    required void Function(SpeechFailure? failure) onDone,
    void Function(double level)? onSoundLevel,
  }) async {
    lastLocaleId = localeId;
    scheduleMicrotask(() {
      if (failure == null) onWords(words, true);
      onDone(failure);
    });
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}

/// Records what the app tried to send to other apps.
class FakeOutbound implements Outbound {
  FakeOutbound({this.canOpen = true});

  bool canOpen;
  final opened = <Uri>[];
  final sharedTexts = <String>[];
  final sharedFiles = <String>[];

  @override
  Future<bool> openExternal(Uri uri) async {
    opened.add(uri);
    return canOpen;
  }

  @override
  Future<void> shareText(String text) async => sharedTexts.add(text);

  @override
  Future<void> shareFile(
    String path, {
    required String mimeType,
    String? name,
  }) async => sharedFiles.add(path);
}

/// Starts the whole app on a typical 1080x2400 phone.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Locale? locale,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool onboarded = true,
  Map<String, Object> prefs = const {},
  AppDatabase? database,
  SpeechService? speech,
  Outbound? outbound,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  SharedPreferences.setMockInitialValues({
    'onboarded': onboarded,
    'currency_code': 'PKR',
    ...prefs,
  });
  PackageInfo.setMockInitialValues(
    appName: 'VoiceLedger',
    packageName: 'com.pixelspushed.voiceledger',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  final shared = await SharedPreferences.getInstance();
  final db = database ?? testDatabase();
  addTearDown(db.close);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(shared),
        databaseProvider.overrideWithValue(db),
        speechServiceProvider.overrideWithValue(speech ?? FakeSpeechService()),
        outboundProvider.overrideWithValue(outbound ?? FakeOutbound()),
      ],
      child: const VoiceLedgerApp(),
    ),
  );
  await tester.pumpAndSettle();
  return shared;
}
