/// What kind of money movement an entry records.
enum EntryType {
  sale('sale'),
  expense('expense'),
  creditGiven('credit_given'),
  paymentReceived('payment_received');

  const EntryType(this.code);

  /// Value stored in the database and used in the parser contract.
  final String code;

  static EntryType? fromCode(String? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }

  /// Credit and repayments only make sense with a named customer.
  bool get needsParty => this == creditGiven || this == paymentReceived;

  /// Whether a separate "paid now" amount applies to this type.
  bool get hasPaidAmount => this == sale || this == expense;
}

enum EntrySource {
  voice,
  typed;

  static EntrySource fromCode(String code) =>
      code == typed.name ? typed : voice;
}

enum EntryStatus {
  pendingParse('pending_parse'),
  needsReview('needs_review'),
  confirmed('confirmed');

  const EntryStatus(this.code);

  final String code;

  static EntryStatus fromCode(String code) =>
      values.firstWhere((s) => s.code == code, orElse: () => needsReview);
}

class Party {
  const Party({
    required this.id,
    required this.name,
    this.phone,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? phone;
  final DateTime createdAt;
}

/// One saved line in the ledger. Money is in minor units of [currency].
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.paidMinor,
    required this.currency,
    this.party,
    this.itemText,
    this.quantity,
    this.note,
    this.rawTranscript,
    required this.source,
    required this.locale,
    required this.status,
    required this.occurredAt,
    required this.createdAt,
    this.deletedAt,
  });

  final String id;
  final EntryType type;
  final int amountMinor;

  /// Cash actually received or paid at the time.
  final int paidMinor;
  final String currency;
  final Party? party;
  final String? itemText;
  final double? quantity;
  final String? note;
  final String? rawTranscript;
  final EntrySource source;
  final String locale;
  final EntryStatus status;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  /// Part of a sale the customer did not pay yet.
  int get unpaidMinor => type == EntryType.sale && paidMinor < amountMinor
      ? amountMinor - paidMinor
      : 0;
}
