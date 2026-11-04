import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/data/db/app_database.dart';
import 'package:voiceledger/data/db/drift_ledger_repository.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/ledger_repository.dart';
import 'package:voiceledger/domain/parsing.dart';
import 'package:voiceledger/domain/pending_queue.dart';

import 'helpers.dart';

EntryOrigin _origin(String said) => EntryOrigin(
  source: EntrySource.voice,
  locale: 'ur-PK',
  currency: 'PKR',
  rawTranscript: said,
  occurredAt: DateTime(2026, 11, 4, 9),
);

void main() {
  group('repository', () {
    late AppDatabase db;
    late DriftLedgerRepository repo;
    setUp(() {
      db = testDatabase();
      repo = DriftLedgerRepository(db);
    });
    tearDown(() => db.close());

    test('keeps, parses, deletes and restores items', () async {
      final id = await repo.savePending(_origin('Ali ko 300 udhaar diya'));
      var items = await repo.pending();
      expect(items.single.isReady, isFalse);
      expect(items.single.transcript, 'Ali ko 300 udhaar diya');
      expect(items.single.origin.locale, 'ur-PK');

      await repo.markParsed(
        id,
        const ParseResult(
          entries: [
            ParsedEntry(
              type: EntryType.creditGiven,
              amount: 300,
              partyName: 'Ali',
              needsReview: {EntryField.party},
            ),
          ],
        ),
      );
      items = await repo.pending();
      final parsed = items.single.result!.entries.single;
      expect(parsed.type, EntryType.creditGiven);
      expect(parsed.amount, 300);
      expect(parsed.needsReview, {EntryField.party});

      await repo.deletePending(id);
      expect(await repo.pending(), isEmpty);
      await repo.restorePending(items.single);
      expect((await repo.pending()).single.isReady, isTrue);
    });

    test('pending items never count in the ledger', () async {
      await repo.savePending(_origin('500 ka maal'));
      expect(await repo.allEntries(), isEmpty);
    });
  });

  group('PendingQueue', () {
    late AppDatabase db;
    late DriftLedgerRepository repo;
    setUp(() {
      db = testDatabase();
      repo = DriftLedgerRepository(db);
    });
    tearDown(() => db.close());

    test('parses waiting items when the parser answers', () async {
      await repo.savePending(_origin('one'));
      await repo.savePending(_origin('two'));
      final parser = FakeParser();
      expect(await PendingQueue(repo, parser).run(), 2);
      expect((await repo.pending()).every((p) => p.isReady), isTrue);

      // Ready items are not parsed again.
      expect(await PendingQueue(repo, parser).run(), 0);
      expect(parser.calls, 2);
    });

    test('stops at the first "no internet" and keeps items waiting', () async {
      await repo.savePending(_origin('one'));
      await repo.savePending(_origin('two'));
      final parser = FakeParser(offline: true);
      expect(await PendingQueue(repo, parser).run(), 0);
      expect(parser.calls, 1);
      expect((await repo.pending()).first.attempts, 0);
    });

    test('after repeated bad answers the owner fills it in by hand', () async {
      await repo.savePending(_origin('one'));
      final queue = PendingQueue(repo, FakeParser(fails: true));
      await queue.run();
      await queue.run();
      expect((await repo.pending()).single.isReady, isFalse);
      await queue.run();
      final item = (await repo.pending()).single;
      expect(item.isReady, isTrue);
      expect(item.result!.entries, isEmpty);
    });
  });

  test('a version 1 database gains the pending table', () async {
    final dir = await Directory.systemTemp.createTemp('vl_migrate');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/ledger.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.customSelect('SELECT 1').get();
    await db.customStatement('DROP TABLE pending_parses');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final repo = DriftLedgerRepository(db);
    await repo.savePending(_origin('after upgrade'));
    expect((await repo.pending()).single.transcript, 'after upgrade');
  });

  testWidgets('offline entry is kept, parsed when online, then confirmed', (
    tester,
  ) async {
    final db = testDatabase();
    final parser = FakeParser(offline: true);
    final online = StreamController<bool>();
    addTearDown(online.close);
    await pumpApp(tester, database: db, parser: parser, online: online.stream);

    await tester.tap(find.text('Type instead'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sold 3 shirts at 500 each');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // The phone's own guess, with the offline note and "Check later".
    expect(find.textContaining('No internet right now'), findsOneWidget);
    expect(find.text('Sale'), findsOneWidget);
    await tester.tap(find.text('Check later when online'));
    await tester.pumpAndSettle();

    expect(find.text('Said while offline'), findsOneWidget);
    expect(find.text('Waiting for internet'), findsOneWidget);

    parser.offline = false;
    online.add(true);
    await tester.pumpAndSettle();
    expect(find.text('Ready to check'), findsOneWidget);

    await tester.tap(find.text('Sold 3 shirts at 500 each'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet right now'), findsNothing);
    expect(find.text('Check later when online'), findsNothing);
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();

    expect(find.text('Entry saved.'), findsOneWidget);
    expect(find.text('Said while offline'), findsNothing);
    expect(find.text('shirts'), findsOneWidget);
    final saved = (await tester.runAsync(
      () => DriftLedgerRepository(db).allEntries(),
    ))!;
    expect(saved.single.amountMinor, 150000);
    expect(saved.single.occurredAt.isBefore(DateTime.now()), isTrue);
  });
}
