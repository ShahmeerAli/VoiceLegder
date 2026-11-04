import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/app/widgets/widgets.dart';
import 'package:voiceledger/data/db/app_database.dart';
import 'package:voiceledger/data/db/drift_ledger_repository.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/entry_draft.dart';
import 'package:voiceledger/domain/ledger_repository.dart';

import 'helpers.dart';

Future<void> seed(WidgetTester tester, AppDatabase db) async {
  final now = DateTime.now();
  final noon = DateTime(now.year, now.month, now.day, 12);
  final yesterday = DateTime(now.year, now.month, now.day - 1, 12);
  EntryOrigin at(DateTime t) => EntryOrigin(
    source: EntrySource.typed,
    locale: 'en',
    currency: 'PKR',
    occurredAt: t,
  );
  final repo = DriftLedgerRepository(db);
  await tester.runAsync(() async {
    await repo.saveDrafts([
      const EntryDraft(type: EntryType.sale, amountMinor: 100000),
      const EntryDraft(type: EntryType.expense, amountMinor: 30000),
    ], at(noon));
    await repo.saveDrafts([
      const EntryDraft(type: EntryType.sale, amountMinor: 70000),
    ], at(yesterday));
  });
}

List<int> amounts(WidgetTester tester) => [
  for (final w in tester.widgetList<AmountText>(find.byType(AmountText)))
    w.amountMinor,
];

void main() {
  testWidgets('summary shows today, yesterday and the last 7 days', (
    tester,
  ) async {
    final db = testDatabase();
    await seed(tester, db);
    await pumpApp(tester, database: db);

    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('2 entries'), findsOneWidget);
    // Sales, cash in, cash out, expenses, cash left.
    expect(amounts(tester), [100000, 100000, 30000, 30000, 70000]);

    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('Yesterday'), findsOneWidget);
    expect(amounts(tester).first, 70000);

    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(find.text('3 entries'), findsOneWidget);
    expect(amounts(tester).first, 170000);
    expect(find.text('SALES BY DAY'), findsOneWidget);
  });

  testWidgets('summary fits with large system text', (tester) async {
    final db = testDatabase();
    await seed(tester, db);
    await pumpApp(tester, database: db, textScale: 2);

    await tester.scrollUntilVisible(find.text('Summary'), 200);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
