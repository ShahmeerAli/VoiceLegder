import 'package:drift/drift.dart';

import '../../domain/entry.dart';

/// Customers and suppliers the shop deals with.
@DataClassName('PartyRow')
class Parties extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get phone => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ledger lines. See CLAUDE.md section 6.
@DataClassName('EntryRow')
@TableIndex(name: 'entries_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'entries_party_id', columns: {#partyId})
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get type => text().map(const EntryTypeConverter())();
  IntColumn get amountMinor => integer().withDefault(const Constant(0))();
  IntColumn get paidMinor => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  TextColumn get partyId => text().nullable().references(Parties, #id)();
  TextColumn get itemText => text().nullable()();
  RealColumn get quantity => real().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get rawTranscript => text().nullable()();
  TextColumn get source => text().map(const EntrySourceConverter())();
  TextColumn get locale => text()();
  TextColumn get status => text().map(const EntryStatusConverter())();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What the owner said while the parser could not be reached. Parsed
/// automatically when the phone is back online, then waits for the owner
/// to check it. Never counted in any total.
@DataClassName('PendingRow')
class PendingParses extends Table {
  TextColumn get id => text()();
  TextColumn get transcript => text()();
  TextColumn get source => text().map(const EntrySourceConverter())();
  TextColumn get locale => text()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  /// Parser result in the contract's JSON shape; null until parsed.
  TextColumn get parsedJson => text().nullable()();

  /// Failed parse attempts (not counting "no internet").
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Stores enums by their contract names ("credit_given"), not Dart names,
/// so renaming a Dart enum never breaks saved data.
class EntryTypeConverter extends TypeConverter<EntryType, String> {
  const EntryTypeConverter();

  @override
  EntryType fromSql(String fromDb) =>
      EntryType.fromCode(fromDb) ??
      (throw FormatException('Unknown entry type', fromDb));

  @override
  String toSql(EntryType value) => value.code;
}

class EntrySourceConverter extends TypeConverter<EntrySource, String> {
  const EntrySourceConverter();

  @override
  EntrySource fromSql(String fromDb) => EntrySource.fromCode(fromDb);

  @override
  String toSql(EntrySource value) => value.name;
}

class EntryStatusConverter extends TypeConverter<EntryStatus, String> {
  const EntryStatusConverter();

  @override
  EntryStatus fromSql(String fromDb) => EntryStatus.fromCode(fromDb);

  @override
  String toSql(EntryStatus value) => value.code;
}
