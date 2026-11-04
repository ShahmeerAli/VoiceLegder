import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:remixicon/remixicon.dart';
import 'package:voiceledger/data/export/csv_export.dart';
import 'package:voiceledger/domain/entry.dart';

import 'helpers.dart';

final _t = DateTime(2026, 11, 4, 9, 5);

LedgerEntry _entry({
  EntryType type = EntryType.sale,
  int amount = 150000,
  int paid = 130000,
  String? item,
  String? said,
  Party? party,
  DateTime? at,
}) => LedgerEntry(
  id: '$type-$amount-$item',
  type: type,
  amountMinor: amount,
  paidMinor: paid,
  currency: 'PKR',
  party: party,
  itemText: item,
  quantity: 3,
  rawTranscript: said,
  source: EntrySource.voice,
  locale: 'en',
  status: EntryStatus.confirmed,
  occurredAt: at ?? _t,
  createdAt: _t,
);

void main() {
  final ali = Party(id: 'a', name: 'Ali', createdAt: _t);

  test('writes a header and one row per entry, oldest first', () {
    final csv = ledgerCsv([
      _entry(item: 'later', at: _t.add(const Duration(hours: 1))),
      _entry(item: 'shirts', party: ali),
    ]);
    expect(csv.startsWith('﻿'), isTrue);
    final lines = csv.substring(1).split('\r\n');
    expect(lines[0], csvHeader.join(','));
    expect(
      lines[1],
      '2026-11-04,09:05,sale,shirts,3,Ali,1500,1300,200,PKR,,voice,',
    );
    expect(lines[2], startsWith('2026-11-04,10:05,sale,later'));
    expect(lines.last, isEmpty);
  });

  test('quotes commas, quotes and new lines', () {
    final csv = ledgerCsv([_entry(item: 'shirt, "blue"', said: 'a\nb')]);
    expect(csv, contains('"shirt, ""blue"""'));
    expect(csv, contains('"a\nb"'));
  });

  test('text that looks like a formula is made safe', () {
    final csv = ledgerCsv([_entry(item: '=HYPERLINK("x")')]);
    expect(csv, contains('"\'=HYPERLINK(""x"")"'));
  });

  test('repayments lower what is owed', () {
    final csv = ledgerCsv([
      _entry(type: EntryType.paymentReceived, amount: 50000, paid: 50000),
    ]);
    expect(csv, contains(',500,500,-500,PKR,'));
  });

  test('writes a dated file', () async {
    final dir = await Directory.systemTemp.createTemp('vl_csv');
    addTearDown(() => dir.delete(recursive: true));
    final file = await writeLedgerCsv([_entry()], dir, now: _t);
    expect(file.path, endsWith('voiceledger-2026-11-04.csv'));
    expect(await file.readAsString(), contains('sale'));
  });

  testWidgets('exporting an empty ledger says so', (tester) async {
    final outbound = FakeOutbound();
    await pumpApp(tester, outbound: outbound);
    await tester.tap(find.byIcon(RemixIcons.settings_3_line));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Export all entries'), 200);
    await tester.tap(find.text('Export all entries'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to export yet.'), findsOneWidget);
    expect(outbound.sharedFiles, isEmpty);
  });
}
