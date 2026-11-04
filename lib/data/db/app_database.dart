import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/entry.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The on-device ledger. Source of truth; works offline.
@DriftDatabase(tables: [Parties, Entries, PendingParses])
class AppDatabase extends _$AppDatabase {
  /// Tests pass an in-memory executor.
  AppDatabase(super.executor);

  AppDatabase.defaults() : this(driftDatabase(name: 'ledger'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(pendingParses);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
