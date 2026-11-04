import 'dart:io';

import '../../core/money.dart';
import '../../domain/entry.dart';
import '../../domain/ledger_math.dart';

/// Column names stay in English and types use their contract codes, so the
/// file reads the same in any spreadsheet whatever the app language.
const csvHeader = [
  'date',
  'time',
  'type',
  'item',
  'quantity',
  'customer',
  'amount',
  'paid',
  'owed_change',
  'currency',
  'note',
  'source',
  'said',
];

/// The whole ledger as CSV (RFC 4180, CRLF line ends), oldest first.
/// Starts with a byte-order mark so Excel shows Urdu and other scripts.
String ledgerCsv(List<LedgerEntry> entries) {
  final sorted = [...entries]
    ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  final buffer = StringBuffer('﻿')..write(_row(csvHeader));
  for (final e in sorted) {
    final t = e.occurredAt;
    buffer.write(
      _row([
        '${t.year}-${_two(t.month)}-${_two(t.day)}',
        '${_two(t.hour)}:${_two(t.minute)}',
        e.type.code,
        _text(e.itemText),
        e.quantity == null ? '' : _number(e.quantity!),
        _text(e.party?.name),
        Money.plain(e.amountMinor, e.currency),
        Money.plain(e.paidMinor, e.currency),
        Money.plain(owedChange(e), e.currency),
        e.currency,
        _text(e.note),
        e.source.name,
        _text(e.rawTranscript),
      ]),
    );
  }
  return buffer.toString();
}

/// Writes [ledgerCsv] to `<dir>/voiceledger-YYYY-MM-DD.csv` and returns
/// the file.
Future<File> writeLedgerCsv(
  List<LedgerEntry> entries,
  Directory dir, {
  DateTime? now,
}) async {
  final d = now ?? DateTime.now();
  final file = File(
    '${dir.path}${Platform.pathSeparator}'
    'voiceledger-${d.year}-${_two(d.month)}-${_two(d.day)}.csv',
  );
  return file.writeAsString(ledgerCsv(entries), flush: true);
}

String _two(int n) => n.toString().padLeft(2, '0');

String _number(double n) =>
    n == n.truncateToDouble() ? n.toInt().toString() : n.toString();

/// Free text from the owner or the parser. A leading = + - @ would make a
/// spreadsheet run it as a formula, so such text gets a leading apostrophe.
String _text(String? value) {
  if (value == null) return '';
  return RegExp(r'^[=+\-@\t\r]').hasMatch(value) ? "'$value" : value;
}

String _row(List<String> cells) => '${cells.map(_quote).join(',')}\r\n';

String _quote(String cell) => RegExp(r'[",\r\n]').hasMatch(cell)
    ? '"${cell.replaceAll('"', '""')}"'
    : cell;
