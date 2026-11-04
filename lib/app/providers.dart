import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/app_database.dart';
import '../data/db/drift_ledger_repository.dart';
import '../data/parser/local_parser.dart';
import '../data/prefs/settings_store.dart';
import '../data/share/outbound.dart';
import '../data/speech/device_speech_service.dart';
import '../data/speech/speech_service.dart';
import '../domain/ledger_repository.dart';
import '../domain/parsing.dart';

/// Loaded once in `main` before the app starts, then overridden.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => SettingsStore(ref.watch(sharedPreferencesProvider)),
);

/// The on-device ledger. Tests override this with an in-memory database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.defaults();
  ref.onDispose(db.close);
  return db;
});

final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => DriftLedgerRepository(ref.watch(databaseProvider)),
);

/// The local rule-based parser until the proxy exists (week 3). From then
/// on this is the online parser, which throws [ParserUnavailable] offline.
final entryParserProvider = Provider<EntryParser>(
  (ref) => ref.watch(localParserProvider),
);

/// The on-phone fallback, used offline so the owner can finish by hand.
final localParserProvider = Provider<EntryParser>(
  (ref) => const LocalEntryParser(),
);

final speechServiceProvider = Provider<SpeechService>(
  (ref) => DeviceSpeechService(),
);

/// WhatsApp links and the share sheet. Tests override this with a fake.
final outboundProvider = Provider<Outbound>((ref) => const DeviceOutbound());

/// Where exported files are written before sharing. Tests use a temp dir.
final exportDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) => getTemporaryDirectory,
);
