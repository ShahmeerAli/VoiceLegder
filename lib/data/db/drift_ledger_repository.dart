import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entry.dart';
import '../../domain/entry_draft.dart';
import '../../domain/ledger_repository.dart';
import '../../domain/parsing.dart';
import '../parser/parser_contract.dart';
import 'app_database.dart';

class DriftLedgerRepository implements LedgerRepository {
  DriftLedgerRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;
  static const _uuid = Uuid();

  $EntriesTable get _entries => _db.entries;
  $PartiesTable get _parties => _db.parties;
  $PendingParsesTable get _pending => _db.pendingParses;

  JoinedSelectStatement<HasResultSet, dynamic> _confirmed(
    Expression<bool>? where,
  ) {
    final query = _db.select(_entries).join([
      leftOuterJoin(_parties, _parties.id.equalsExp(_entries.partyId)),
    ]);
    Expression<bool> filter =
        _entries.deletedAt.isNull() &
        _entries.status.equalsValue(EntryStatus.confirmed);
    if (where != null) filter = filter & where;
    query
      ..where(filter)
      ..orderBy([
        OrderingTerm.desc(_entries.occurredAt),
        OrderingTerm.desc(_entries.createdAt),
      ]);
    return query;
  }

  Stream<List<LedgerEntry>> _watch(
    JoinedSelectStatement<HasResultSet, dynamic> query,
  ) => query.watch().map(
    (rows) => [
      for (final row in rows)
        _toEntry(row.readTable(_entries), row.readTableOrNull(_parties)),
    ],
  );

  @override
  Stream<List<LedgerEntry>> watchEntries({int? limit, EntryType? type}) {
    final query = _confirmed(
      type == null ? null : _entries.type.equalsValue(type),
    );
    if (limit != null) query.limit(limit);
    return _watch(query);
  }

  @override
  Future<List<LedgerEntry>> allEntries() async => [
    for (final row in await _confirmed(null).get())
      _toEntry(row.readTable(_entries), row.readTableOrNull(_parties)),
  ];

  @override
  Stream<List<LedgerEntry>> watchBetween(DateTime from, DateTime to) => _watch(
    _confirmed(
      _entries.occurredAt.isBiggerOrEqualValue(from) &
          _entries.occurredAt.isSmallerThanValue(to),
    ),
  );

  @override
  Stream<List<LedgerEntry>> watchPartyEntries() =>
      _watch(_confirmed(_entries.partyId.isNotNull()));

  @override
  Future<List<Party>> parties() async {
    final rows = await (_db.select(
      _parties,
    )..orderBy([(p) => OrderingTerm.asc(p.name)])).get();
    return rows.map(_toParty).toList();
  }

  @override
  Stream<List<Party>> watchParties() =>
      (_db.select(_parties)..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .watch()
          .map((rows) => rows.map(_toParty).toList());

  @override
  Future<void> updateParty(
    String id, {
    required String name,
    String? phone,
  }) async {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError.value(name, 'name');
    final cleanPhone = phone?.trim();
    await _db.transaction(() async {
      final clash =
          await (_db.select(_parties)
                ..where(
                  (p) =>
                      p.name.lower().equals(clean.toLowerCase()) &
                      p.id.equals(id).not(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (clash != null) throw DuplicatePartyName(clean);
      await (_db.update(_parties)..where((p) => p.id.equals(id))).write(
        PartiesCompanion(
          name: Value(clean),
          phone: Value(
            cleanPhone == null || cleanPhone.isEmpty ? null : cleanPhone,
          ),
        ),
      );
    });
  }

  @override
  Future<List<String>> saveDrafts(List<EntryDraft> drafts, EntryOrigin origin) {
    for (final draft in drafts) {
      if (!draft.isReady) {
        throw ArgumentError('Draft is not ready: ${draft.problems}');
      }
    }
    return _db.transaction(() async {
      final now = _now();
      final ids = <String>[];
      for (final draft in drafts) {
        final partyId = draft.partyName == null
            ? null
            : await _findOrCreateParty(draft.partyName!, now);
        final id = _uuid.v4();
        await _db
            .into(_entries)
            .insert(
              EntriesCompanion.insert(
                id: id,
                type: draft.type!,
                amountMinor: Value(draft.amountMinor!),
                paidMinor: Value(draft.effectivePaidMinor!),
                currency: origin.currency,
                partyId: Value(partyId),
                itemText: Value(draft.itemText),
                quantity: Value(draft.quantity),
                note: Value(draft.note),
                rawTranscript: Value(origin.rawTranscript),
                source: origin.source,
                locale: origin.locale,
                status: EntryStatus.confirmed,
                occurredAt: origin.occurredAt,
                createdAt: now,
              ),
            );
        ids.add(id);
      }
      return ids;
    });
  }

  Future<String> _findOrCreateParty(String name, DateTime now) async {
    final existing =
        await (_db.select(_parties)
              ..where((p) => p.name.lower().equals(name.toLowerCase()))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    final id = _uuid.v4();
    await _db
        .into(_parties)
        .insert(PartiesCompanion.insert(id: id, name: name, createdAt: now));
    return id;
  }

  @override
  Future<String> savePending(EntryOrigin origin) async {
    final transcript = origin.rawTranscript;
    if (transcript == null || transcript.trim().isEmpty) {
      throw ArgumentError('A pending parse needs a transcript');
    }
    final id = _uuid.v4();
    await _db
        .into(_pending)
        .insert(
          PendingParsesCompanion.insert(
            id: id,
            transcript: transcript,
            source: origin.source,
            locale: origin.locale,
            currency: origin.currency,
            occurredAt: origin.occurredAt,
            createdAt: _now(),
          ),
        );
    return id;
  }

  SimpleSelectStatement<$PendingParsesTable, PendingRow> _pendingQuery() =>
      _db.select(_pending)..orderBy([(p) => OrderingTerm.asc(p.createdAt)]);

  @override
  Stream<List<PendingParse>> watchPending() =>
      _pendingQuery().watch().map((rows) => rows.map(_toPending).toList());

  @override
  Future<List<PendingParse>> pending() async =>
      (await _pendingQuery().get()).map(_toPending).toList();

  @override
  Future<void> markParsed(String id, ParseResult result) =>
      (_db.update(_pending)..where((p) => p.id.equals(id))).write(
        PendingParsesCompanion(parsedJson: Value(_encode(result))),
      );

  @override
  Future<void> markAttempt(String id) => _db.customUpdate(
    'UPDATE pending_parses SET attempts = attempts + 1 WHERE id = ?',
    variables: [Variable.withString(id)],
    updates: {_pending},
  );

  @override
  Future<void> deletePending(String id) =>
      (_db.delete(_pending)..where((p) => p.id.equals(id))).go();

  @override
  Future<void> restorePending(PendingParse item) => _db
      .into(_pending)
      .insertOnConflictUpdate(
        PendingParsesCompanion.insert(
          id: item.id,
          transcript: item.transcript,
          source: item.origin.source,
          locale: item.origin.locale,
          currency: item.origin.currency,
          occurredAt: item.origin.occurredAt,
          createdAt: item.createdAt,
          parsedJson: Value(item.result == null ? null : _encode(item.result!)),
          attempts: Value(item.attempts),
        ),
      );

  static String _encode(ParseResult result) =>
      jsonEncode(ParserContract.encode(result));

  static PendingParse _toPending(PendingRow row) {
    ParseResult? result;
    if (row.parsedJson != null) {
      try {
        result = ParserContract.decode(jsonDecode(row.parsedJson!));
      } on FormatException {
        // A stored result we can no longer read: parse it again.
        result = null;
      }
    }
    return PendingParse(
      id: row.id,
      origin: EntryOrigin(
        source: row.source,
        locale: row.locale,
        currency: row.currency,
        rawTranscript: row.transcript,
        occurredAt: row.occurredAt,
      ),
      createdAt: row.createdAt,
      result: result,
      attempts: row.attempts,
    );
  }

  @override
  Future<void> softDelete(List<String> ids) =>
      (_db.update(_entries)..where((e) => e.id.isIn(ids))).write(
        EntriesCompanion(deletedAt: Value(_now())),
      );

  @override
  Future<void> restore(List<String> ids) =>
      (_db.update(_entries)..where((e) => e.id.isIn(ids))).write(
        const EntriesCompanion(deletedAt: Value(null)),
      );

  static Party _toParty(PartyRow row) => Party(
    id: row.id,
    name: row.name,
    phone: row.phone,
    createdAt: row.createdAt,
  );

  static LedgerEntry _toEntry(EntryRow row, PartyRow? party) => LedgerEntry(
    id: row.id,
    type: row.type,
    amountMinor: row.amountMinor,
    paidMinor: row.paidMinor,
    currency: row.currency,
    party: party == null ? null : _toParty(party),
    itemText: row.itemText,
    quantity: row.quantity,
    note: row.note,
    rawTranscript: row.rawTranscript,
    source: row.source,
    locale: row.locale,
    status: row.status,
    occurredAt: row.occurredAt,
    createdAt: row.createdAt,
    deletedAt: row.deletedAt,
  );
}
