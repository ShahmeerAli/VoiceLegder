import 'entry.dart';

/// Ledger rules from CLAUDE.md section 6. Pure functions, no Flutter.

/// Only confirmed, not-deleted entries count toward any total.
bool countsInTotals(LedgerEntry entry) =>
    !entry.isDeleted && entry.status == EntryStatus.confirmed;

/// When the parser leaves "paid" empty: sales, expenses and repayments are
/// fully paid; credit given is unpaid.
int defaultPaidMinor(EntryType type, int amountMinor) =>
    type == EntryType.creditGiven ? 0 : amountMinor;

/// How much one entry changes what its customer owes us.
int owedChange(LedgerEntry entry) => switch (entry.type) {
  EntryType.sale => entry.amountMinor - entry.paidMinor,
  EntryType.creditGiven => entry.amountMinor,
  EntryType.paymentReceived => -entry.amountMinor,
  EntryType.expense => 0,
};

/// What a customer owes, given all of their entries. Negative means the
/// customer paid in advance.
int owedBy(Iterable<LedgerEntry> entries) => entries
    .where(countsInTotals)
    .fold(0, (sum, entry) => sum + owedChange(entry));

/// Balance per party id. Entries without a party are ignored.
Map<String, int> balancesByParty(Iterable<LedgerEntry> entries) {
  final balances = <String, int>{};
  for (final entry in entries.where(countsInTotals)) {
    final id = entry.party?.id;
    if (id == null) continue;
    balances[id] = (balances[id] ?? 0) + owedChange(entry);
  }
  return balances;
}

/// Total customers owe us. Advances (negative balances) are not subtracted
/// from other customers' debts.
int totalOwed(Iterable<LedgerEntry> entries) => balancesByParty(
  entries,
).values.where((balance) => balance > 0).fold(0, (a, b) => a + b);

/// Totals for a set of entries, usually one day.
class DayTotals {
  const DayTotals({
    this.salesMinor = 0,
    this.expensesMinor = 0,
    this.cashInMinor = 0,
    this.cashOutMinor = 0,
  });

  factory DayTotals.of(Iterable<LedgerEntry> entries) {
    var sales = 0, expenses = 0, cashIn = 0, cashOut = 0;
    for (final entry in entries.where(countsInTotals)) {
      switch (entry.type) {
        case EntryType.sale:
          sales += entry.amountMinor;
          cashIn += entry.paidMinor;
        case EntryType.expense:
          expenses += entry.amountMinor;
          cashOut += entry.paidMinor;
        case EntryType.paymentReceived:
          cashIn += entry.amountMinor;
        case EntryType.creditGiven:
          break;
      }
    }
    return DayTotals(
      salesMinor: sales,
      expensesMinor: expenses,
      cashInMinor: cashIn,
      cashOutMinor: cashOut,
    );
  }

  static const zero = DayTotals();

  final int salesMinor;
  final int expensesMinor;
  final int cashInMinor;
  final int cashOutMinor;

  @override
  bool operator ==(Object other) =>
      other is DayTotals &&
      other.salesMinor == salesMinor &&
      other.expensesMinor == expensesMinor &&
      other.cashInMinor == cashInMinor &&
      other.cashOutMinor == cashOutMinor;

  @override
  int get hashCode =>
      Object.hash(salesMinor, expensesMinor, cashInMinor, cashOutMinor);

  @override
  String toString() =>
      'DayTotals(sales: $salesMinor, expenses: $expensesMinor, '
      'cashIn: $cashInMinor, cashOut: $cashOutMinor)';
}

/// One customer with what they owe and when they last had an entry.
class PartyBalance {
  const PartyBalance({
    required this.party,
    required this.balanceMinor,
    required this.lastActivity,
  });

  final Party party;

  /// Positive: the customer owes us. Negative: they paid in advance.
  final int balanceMinor;
  final DateTime lastActivity;
}

/// Customers with their balances: those who owe most first, then the rest
/// by latest activity. Parties that only appear on expenses (suppliers) are
/// left out, as are parties with no remaining entries.
List<PartyBalance> customerBalances(
  Iterable<Party> parties,
  Iterable<LedgerEntry> entries,
) {
  final balances = <String, int>{};
  final latest = <String, DateTime>{};
  for (final entry in entries.where(countsInTotals)) {
    final id = entry.party?.id;
    if (id == null || entry.type == EntryType.expense) continue;
    balances[id] = (balances[id] ?? 0) + owedChange(entry);
    final last = latest[id];
    if (last == null || entry.occurredAt.isAfter(last)) {
      latest[id] = entry.occurredAt;
    }
  }
  final result = [
    for (final party in parties)
      if (balances.containsKey(party.id))
        PartyBalance(
          party: party,
          balanceMinor: balances[party.id]!,
          lastActivity: latest[party.id]!,
        ),
  ];
  result.sort((a, b) {
    final aOwes = a.balanceMinor > 0, bOwes = b.balanceMinor > 0;
    if (aOwes != bOwes) return aOwes ? -1 : 1;
    if (aOwes && a.balanceMinor != b.balanceMinor) {
      return b.balanceMinor.compareTo(a.balanceMinor);
    }
    return b.lastActivity.compareTo(a.lastActivity);
  });
  return result;
}
