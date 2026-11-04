import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/data/db/app_database.dart';
import 'package:voiceledger/data/db/drift_ledger_repository.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/entry_draft.dart';
import 'package:voiceledger/domain/ledger_math.dart';
import 'package:voiceledger/domain/ledger_repository.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late DriftLedgerRepository repo;
  final morning = DateTime(2026, 11, 3, 9);

  EntryOrigin origin([DateTime? at]) => EntryOrigin(
    source: EntrySource.voice,
    locale: 'en-PK',
    currency: 'PKR',
    rawTranscript: 'test',
    occurredAt: at ?? morning,
  );

  setUp(() {
    db = testDatabase();
    repo = DriftLedgerRepository(db, clock: () => morning);
  });
  tearDown(() => db.close());

  test('saves a sale with a new customer and reads it back', () async {
    await repo.saveDrafts([
      const EntryDraft(
        type: EntryType.sale,
        amountMinor: 150000,
        paidMinor: 130000,
        partyName: 'Ali',
        itemText: 'shirts',
        quantity: 3,
      ),
    ], origin());

    final entries = await repo.watchEntries().first;
    final entry = entries.single;
    expect(entry.type, EntryType.sale);
    expect(entry.amountMinor, 150000);
    expect(entry.paidMinor, 130000);
    expect(entry.party?.name, 'Ali');
    expect(entry.status, EntryStatus.confirmed);
    expect(entry.rawTranscript, 'test');
    expect(entry.quantity, 3);
  });

  test('stores entry types by their contract names', () async {
    await repo.saveDrafts([
      const EntryDraft(
        type: EntryType.creditGiven,
        amountMinor: 30000,
        partyName: 'Ramesh',
      ),
    ], origin());
    final row = await db
        .customSelect('SELECT type, status FROM entries')
        .getSingle();
    expect(row.read<String>('type'), 'credit_given');
    expect(row.read<String>('status'), 'confirmed');
  });

  test('matches an existing customer ignoring case', () async {
    await repo.saveDrafts([
      const EntryDraft(
        type: EntryType.creditGiven,
        amountMinor: 300,
        partyName: 'Ali',
      ),
      const EntryDraft(
        type: EntryType.paymentReceived,
        amountMinor: 100,
        partyName: 'ali',
      ),
    ], origin());
    expect((await repo.parties()).map((p) => p.name), ['Ali']);
    final entries = await repo.watchPartyEntries().first;
    expect(owedBy(entries), 200);
  });

  test('fills in the default paid amount', () async {
    await repo.saveDrafts([
      const EntryDraft(type: EntryType.sale, amountMinor: 500),
      const EntryDraft(
        type: EntryType.creditGiven,
        amountMinor: 300,
        partyName: 'Sara',
        paidMinor: 300, // ignored: credit is always unpaid
      ),
    ], origin());
    final entries = await repo.watchEntries().first;
    expect(
      {for (final e in entries) e.type: e.paidMinor},
      {EntryType.sale: 500, EntryType.creditGiven: 0},
    );
  });

  test('refuses drafts that are not ready', () {
    expect(
      () => repo.saveDrafts([
        const EntryDraft(type: EntryType.creditGiven, amountMinor: 300),
      ], origin()),
      throwsArgumentError,
    );
  });

  test('soft delete hides an entry and restore brings it back', () async {
    final ids = await repo.saveDrafts([
      const EntryDraft(type: EntryType.sale, amountMinor: 500),
    ], origin());
    await repo.softDelete(ids);
    expect(await repo.watchEntries().first, isEmpty);
    await repo.restore(ids);
    expect(await repo.watchEntries().first, hasLength(1));
  });

  test('filters by type and by day', () async {
    await repo.saveDrafts([
      const EntryDraft(type: EntryType.sale, amountMinor: 500),
      const EntryDraft(type: EntryType.expense, amountMinor: 200),
    ], origin());
    await repo.saveDrafts([
      const EntryDraft(type: EntryType.sale, amountMinor: 900),
    ], origin(DateTime(2026, 11, 2, 18)));

    final sales = await repo.watchEntries(type: EntryType.sale).first;
    expect(sales.map((e) => e.amountMinor), [500, 900]); // newest first

    final today = await repo
        .watchBetween(DateTime(2026, 11, 3), DateTime(2026, 11, 4))
        .first;
    expect(
      DayTotals.of(today),
      const DayTotals(
        salesMinor: 500,
        expensesMinor: 200,
        cashInMinor: 500,
        cashOutMinor: 200,
      ),
    );
  });

  test(
    'renames a customer and sets a phone; duplicate names are refused',
    () async {
      await repo.saveDrafts([
        const EntryDraft(
          type: EntryType.creditGiven,
          amountMinor: 1,
          partyName: 'Ali',
        ),
        const EntryDraft(
          type: EntryType.creditGiven,
          amountMinor: 1,
          partyName: 'Sara',
        ),
      ], origin());
      final ali = (await repo.parties()).firstWhere((p) => p.name == 'Ali');

      await repo.updateParty(ali.id, name: ' Ali Khan ', phone: '0300 1234567');
      var parties = await repo.watchParties().first;
      expect(parties.first.name, 'Ali Khan');
      expect(parties.first.phone, '0300 1234567');

      await repo.updateParty(ali.id, name: 'Ali Khan', phone: '');
      parties = await repo.watchParties().first;
      expect(parties.first.phone, isNull);

      expect(
        () => repo.updateParty(ali.id, name: 'sara'),
        throwsA(isA<DuplicatePartyName>()),
      );
    },
  );
}
