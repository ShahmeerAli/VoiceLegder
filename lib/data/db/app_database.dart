import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/entry.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The on-device ledger. Source of truth; works offline.
@DriftDatabase(tables: [Parties, Entries])
class AppDatabase extends _$AppDatabase {
  /// Tests pass an in-memory executor.
  AppDatabase(super.executor);

  AppDatabase.defaults() : this(driftDatabase(name: 'ledger'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
