import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/domain/entry.dart';
import 'package:voiceledger/domain/ledger_math.dart';

final _t = DateTime(2026, 11, 3, 10);
final _ali = Party(id: 'ali', name: 'Ali', createdAt: _t);
final _sara = Party(id: 'sara', name: 'Sara', createdAt: _t);

LedgerEntry entry(
  EntryType type,
  int amount, {
  int? paid,
  Party? party,
  EntryStatus status = EntryStatus.confirmed,
  bool deleted = false,
}) => LedgerEntry(
  id: '${type.code}-$amount-${paid ?? ''}',
  type: type,
  amountMinor: amount,
  paidMinor: paid ?? defaultPaidMinor(type, amount),
  currency: 'PKR',
  party: party,
  source: EntrySource.voice,
  locale: 'en',
  status: status,
  occurredAt: _t,
  createdAt: _t,
  deletedAt: deleted ? _t : null,
);

void main() {
  group('defaultPaidMinor', () {
    test('sales, expenses and repayments are fully paid', () {
      expect(defaultPaidMinor(EntryType.sale, 500), 500);
      expect(defaultPaidMinor(EntryType.expense, 500), 500);
      expect(defaultPaidMinor(EntryType.paymentReceived, 500), 500);
    });

    test('credit given is unpaid', () {
      expect(defaultPaidMinor(EntryType.creditGiven, 500), 0);
    });
  });

  group('owedBy', () {
    test('follows the CLAUDE.md formula', () {
      final entries = [
        entry(EntryType.sale, 1500, paid: 1300, party: _ali), // +200
        entry(EntryType.creditGiven, 300, party: _ali), // +300
        entry(EntryType.paymentReceived, 100, party: _ali), // -100
        entry(EntryType.expense, 999, party: _ali), // 0
      ];
      expect(owedBy(entries), 400);
    });

    test('ignores deleted and unconfirmed entries', () {
      final entries = [
        entry(EntryType.creditGiven, 300, party: _ali),
        entry(EntryType.creditGiven, 50, party: _ali, deleted: true),
        entry(
          EntryType.creditGiven,
          70,
          party: _ali,
          status: EntryStatus.pendingParse,
        ),
      ];
      expect(owedBy(entries), 300);
    });

    test('can go negative when a customer pays in advance', () {
      expect(
        owedBy([entry(EntryType.paymentReceived, 200, party: _ali)]),
        -200,
      );
    });
  });

  group('balances and total owed', () {
    test('groups by party and skips entries without one', () {
      final entries = [
        entry(EntryType.creditGiven, 300, party: _ali),
        entry(EntryType.sale, 1000, paid: 400, party: _sara),
        entry(EntryType.sale, 800, paid: 0), // no party
      ];
      expect(balancesByParty(entries), {'ali': 300, 'sara': 600});
      expect(totalOwed(entries), 900);
    });

    test('advances do not reduce what others owe', () {
      final entries = [
        entry(EntryType.creditGiven, 300, party: _ali),
        entry(EntryType.paymentReceived, 500, party: _sara),
      ];
      expect(totalOwed(entries), 300);
    });
  });

  group('DayTotals', () {
    test('sums sales, expenses and cash in and out', () {
      final totals = DayTotals.of([
        entry(EntryType.sale, 1500, paid: 1300, party: _ali),
        entry(EntryType.sale, 500),
        entry(EntryType.expense, 2000, paid: 1500),
        entry(EntryType.paymentReceived, 200, party: _ali),
        entry(EntryType.creditGiven, 300, party: _ali),
      ]);
      expect(
        totals,
        const DayTotals(
          salesMinor: 2000,
          expensesMinor: 2000,
          cashInMinor: 1300 + 500 + 200,
          cashOutMinor: 1500,
        ),
      );
    });

    test('is zero for an empty day and ignores deleted entries', () {
      expect(DayTotals.of([]), DayTotals.zero);
      expect(
        DayTotals.of([entry(EntryType.sale, 500, deleted: true)]),
        DayTotals.zero,
      );
    });
  });

  group('customerBalances', () {
    final supplier = Party(id: 'sup', name: 'Wholesaler', createdAt: _t);
    final bilal = Party(id: 'bilal', name: 'Bilal', createdAt: _t);

    test('owing customers first, most owed first; suppliers left out', () {
      final result = customerBalances(
        [_ali, bilal, _sara, supplier],
        [
          entry(EntryType.creditGiven, 300, party: _ali),
          entry(EntryType.sale, 1000, paid: 0, party: _sara),
          entry(EntryType.paymentReceived, 50, party: bilal),
          entry(EntryType.expense, 2000, party: supplier),
        ],
      );
      expect([for (final b in result) b.party.name], ['Sara', 'Ali', 'Bilal']);
      expect([for (final b in result) b.balanceMinor], [1000, 300, -50]);
    });

    test('deleted entries do not count', () {
      final result = customerBalances(
        [_ali],
        [entry(EntryType.creditGiven, 300, party: _ali, deleted: true)],
      );
      expect(result, isEmpty);
    });
  });
}
