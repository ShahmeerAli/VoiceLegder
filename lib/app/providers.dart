import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/proxy_config.dart';
import '../data/db/app_database.dart';
import '../data/db/drift_ledger_repository.dart';
import '../data/parser/fallback_parser.dart';
import '../data/parser/local_parser.dart';
import '../data/parser/online_parser.dart';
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

/// When the proxy is configured (via `--dart-define=PROXY_URL=...`), tries
/// the online Hugging Face parser first and falls back to the local
/// rule-based parser on network failures. When no URL is set, uses the
/// local parser only.
final entryParserProvider = Provider<EntryParser>((ref) {
  if (!ProxyConfig.isEnabled) return ref.watch(localParserProvider);
  return FallbackEntryParser(
    primary: ref.watch(onlineParserProvider),
    fallback: ref.watch(localParserProvider),
  );
});

/// The on-phone fallback, used offline so the owner can finish by hand.
final localParserProvider = Provider<EntryParser>(
  (ref) => const LocalEntryParser(),
);

/// The Hugging Face proxy parser. Only used when [ProxyConfig.isEnabled].
final onlineParserProvider = Provider<EntryParser>(
  (ref) => OnlineEntryParser(
    proxyBaseUrl: ProxyConfig.proxyUrl,
    appSecret: ProxyConfig.appSecret.isEmpty ? null : ProxyConfig.appSecret,
  ),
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
