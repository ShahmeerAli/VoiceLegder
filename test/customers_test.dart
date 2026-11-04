import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/data/db/app_database.dart';
import 'package:voiceledger/data/db/drift_ledger_repository.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/entry_draft.dart';
import 'package:voiceledger/domain/ledger_repository.dart';

import 'helpers.dart';

Future<void> seed(WidgetTester tester, AppDatabase db) async {
  await tester.runAsync(
    () => DriftLedgerRepository(db).saveDrafts(
      [
        const EntryDraft(
          type: EntryType.creditGiven,
          amountMinor: 30000,
          partyName: 'Ali',
        ),
        const EntryDraft(
          type: EntryType.sale,
          amountMinor: 50000,
          partyName: 'Sara',
        ),
      ],
      EntryOrigin(
        source: EntrySource.typed,
        locale: 'en',
        currency: 'PKR',
        occurredAt: DateTime.now(),
      ),
    ),
  );
}

void main() {
  testWidgets('customer list shows who owes, and a reminder goes to WhatsApp', (
    tester,
  ) async {
    final db = testDatabase();
    final outbound = FakeOutbound();
    await seed(tester, db);
    await pumpApp(tester, database: db, outbound: outbound);

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    expect(find.text('1 customer owes you'), findsOneWidget);
    expect(find.text('Owes 300'), findsOneWidget);
    expect(find.text('Settled'), findsOneWidget);

    await tester.tap(find.text('Ali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add phone number'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '+92 300 1234567');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('+92 300 1234567'), findsOneWidget);

    await tester.tap(find.text('Send reminder on WhatsApp'));
    await tester.pumpAndSettle();
    final uri = outbound.opened.single;
    expect(uri.host, 'wa.me');
    expect(uri.path, '/923001234567');
    expect(uri.queryParameters['text'], contains('PKR 300'));
  });

  testWidgets('without a phone the reminder opens the share sheet', (
    tester,
  ) async {
    final db = testDatabase();
    final outbound = FakeOutbound();
    await seed(tester, db);
    await pumpApp(tester, database: db, outbound: outbound);

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send reminder on WhatsApp'));
    await tester.pumpAndSettle();
    expect(outbound.opened, isEmpty);
    expect(outbound.sharedTexts.single, contains('Ali'));
  });

  testWidgets('payment received from the customer page settles the balance', (
    tester,
  ) async {
    final db = testDatabase();
    await seed(tester, db);
    await pumpApp(tester, database: db);

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment received'));
    await tester.pumpAndSettle();

    expect(find.text('Check and save'), findsOneWidget);
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();

    expect(find.text('SETTLED'), findsOneWidget);
    expect(find.text('Send reminder on WhatsApp'), findsNothing);
  });
}
