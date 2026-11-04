import 'entry.dart';

/// A field the parser could not be sure about. Names match the parser
/// contract (CLAUDE.md section 8).
enum EntryField {
  type('type'),
  amount('amount'),
  paid('paid'),
  party('party_name'),
  item('item_text'),
  quantity('quantity'),
  currency('currency'),
  note('note');

  const EntryField(this.code);

  final String code;

  static EntryField? fromCode(String code) {
    for (final field in values) {
      if (field.code == code) return field;
    }
    return null;
  }
}

/// What gets sent to a parser.
class ParseRequest {
  const ParseRequest({
    required this.transcript,
    required this.locale,
    required this.currency,
    this.knownParties = const [],
  });

  final String transcript;

  /// Speech or app locale, for example "ur-PK".
  final String locale;
  final String currency;

  /// Names already in the ledger, so the parser can match spellings.
  final List<String> knownParties;
}

/// One entry as understood by a parser. Amounts are in major units.
class ParsedEntry {
  const ParsedEntry({
    this.type,
    this.amount,
    this.paid,
    this.currency,
    this.partyName,
    this.itemText,
    this.quantity,
    this.note,
    this.needsReview = const {},
  });

  final EntryType? type;
  final num? amount;
  final num? paid;
  final String? currency;
  final String? partyName;
  final String? itemText;
  final num? quantity;
  final String? note;
  final Set<EntryField> needsReview;

  @override
  String toString() =>
      'ParsedEntry(${type?.code}, amount: $amount, paid: $paid, '
      'party: $partyName, item: $itemText, qty: $quantity, '
      'review: ${needsReview.map((f) => f.code).toList()})';
}

class ParseResult {
  const ParseResult({
    required this.entries,
    this.languageDetected,
    this.unparsedText = '',
  });

  final List<ParsedEntry> entries;
  final String? languageDetected;
  final String unparsedText;
}

/// The parser could not be reached (no internet, server down). The entry
/// can still be finished by hand or kept to check later.
class ParserUnavailable implements Exception {
  const ParserUnavailable([this.reason]);

  final String? reason;

  @override
  String toString() => 'ParserUnavailable($reason)';
}

/// Turns a transcript into entries. The online implementation calls our
/// proxy; the local one runs on the phone.
abstract interface class EntryParser {
  Future<ParseResult> parse(ParseRequest request);
}
