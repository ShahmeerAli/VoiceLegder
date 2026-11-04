import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/entry.dart';
import '../../domain/ledger_math.dart';

/// How many entries the home screen shows.
const homeEntryLimit = 8;

/// How many entries the full ledger loads. Paging comes later.
const ledgerEntryLimit = 500;

final recentEntriesProvider = StreamProvider<List<LedgerEntry>>(
  (ref) =>
      ref.watch(ledgerRepositoryProvider).watchEntries(limit: homeEntryLimit),
);

/// Full ledger, optionally filtered by type.
final ledgerEntriesProvider =
    StreamProvider.family<List<LedgerEntry>, EntryType?>(
      (ref, type) => ref
          .watch(ledgerRepositoryProvider)
          .watchEntries(limit: ledgerEntryLimit, type: type),
    );

final todayEntriesProvider = StreamProvider<List<LedgerEntry>>((ref) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month, now.day + 1);
  return ref.watch(ledgerRepositoryProvider).watchBetween(start, end);
});

/// Confirmed entries with `from <= occurredAt < to`, for the summary.
final entriesBetweenProvider =
    StreamProvider.family<List<LedgerEntry>, (DateTime, DateTime)>(
      (ref, range) =>
          ref.watch(ledgerRepositoryProvider).watchBetween(range.$1, range.$2),
    );

final todayTotalsProvider = Provider<DayTotals>((ref) {
  final entries = ref.watch(todayEntriesProvider).value;
  return entries == null ? DayTotals.zero : DayTotals.of(entries);
});

final partyEntriesProvider = StreamProvider<List<LedgerEntry>>(
  (ref) => ref.watch(ledgerRepositoryProvider).watchPartyEntries(),
);

/// What all customers owe the shop together.
final totalOwedProvider = Provider<int>((ref) {
  final entries = ref.watch(partyEntriesProvider).value;
  return entries == null ? 0 : totalOwed(entries);
});

/// Entries the owner just swiped away. Hidden at once, before the database
/// stream catches up, so a dismissed tile never stays on screen.
class HiddenEntries extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void hide(String id) => state = {...state, id};

  void show(String id) => state = {...state}..remove(id);
}

final hiddenEntriesProvider = NotifierProvider<HiddenEntries, Set<String>>(
  HiddenEntries.new,
);
