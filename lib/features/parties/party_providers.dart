import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/entry.dart';
import '../../domain/ledger_math.dart';
import '../ledger/ledger_providers.dart';

final partiesProvider = StreamProvider<List<Party>>(
  (ref) => ref.watch(ledgerRepositoryProvider).watchParties(),
);

/// Customers with balances, those who owe most first. Null while loading.
final customerBalancesProvider = Provider<List<PartyBalance>?>((ref) {
  final parties = ref.watch(partiesProvider).value;
  final entries = ref.watch(partyEntriesProvider).value;
  if (parties == null || entries == null) return null;
  return customerBalances(parties, entries);
});

/// One party, or null if it is still loading or no longer exists.
final partyProvider = Provider.family<Party?, String>((ref, id) {
  final parties = ref.watch(partiesProvider).value ?? const [];
  for (final party in parties) {
    if (party.id == id) return party;
  }
  return null;
});

/// Every confirmed entry of one party, newest first.
final entriesOfPartyProvider = Provider.family<List<LedgerEntry>, String>((
  ref,
  id,
) {
  final entries = ref.watch(partyEntriesProvider).value ?? const [];
  return [
    for (final e in entries)
      if (e.party?.id == id) e,
  ];
});
