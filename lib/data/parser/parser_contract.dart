import '../../domain/entry.dart';
import '../../domain/parsing.dart';

/// Validates the proxy's JSON against the parser contract (CLAUDE.md
/// section 8) and turns it into a [ParseResult].
///
/// Strict: unknown or missing keys and wrong types are rejected with a
/// [FormatException], so a bad model answer never reaches the ledger.
/// Text is trimmed and clamped to sane lengths.
abstract final class ParserContract {
  static const maxEntries = 20;
  static const maxTextLength = 80;
  static const maxNoteLength = 200;

  /// Larger than any real shop amount; protects the integer columns.
  static const maxAmount = 1e12;

  static const _topKeys = {'entries', 'language_detected', 'unparsed_text'};
  static const _entryKeys = {
    'type',
    'amount',
    'paid',
    'currency',
    'party_name',
    'item_text',
    'quantity',
    'note',
    'needs_review',
  };

  static ParseResult decode(Object? json) {
    final map = _map(json, _topKeys, 'response');
    final rawEntries = map['entries'];
    if (rawEntries is! List) _fail('entries must be a list');
    if (rawEntries.length > maxEntries) _fail('too many entries');
    return ParseResult(
      entries: [for (final raw in rawEntries) _entry(raw)],
      languageDetected: _text(
        map['language_detected'],
        'language_detected',
        16,
      ),
      unparsedText:
          _text(map['unparsed_text'], 'unparsed_text', maxNoteLength) ?? '',
    );
  }

  /// The reverse of [decode], for storing a result on the phone.
  static Map<String, Object?> encode(ParseResult result) => {
    'entries': [
      for (final e in result.entries)
        {
          'type': e.type?.code,
          'amount': e.amount,
          'paid': e.paid,
          'currency': e.currency,
          'party_name': e.partyName,
          'item_text': e.itemText,
          'quantity': e.quantity,
          'note': e.note,
          'needs_review': [for (final f in e.needsReview) f.code],
        },
    ],
    'language_detected': result.languageDetected,
    'unparsed_text': result.unparsedText,
  };

  static ParsedEntry _entry(Object? json) {
    final map = _map(json, _entryKeys, 'entry');

    final review = <EntryField>{};
    final rawReview = map['needs_review'];
    if (rawReview is! List) _fail('needs_review must be a list');
    for (final code in rawReview) {
      if (code is! String) _fail('needs_review items must be strings');
      final field = EntryField.fromCode(code);
      if (field == null) _fail('unknown needs_review field "$code"');
      review.add(field);
    }

    final rawType = map['type'];
    EntryType? type;
    if (rawType != null) {
      if (rawType is! String) _fail('type must be a string');
      type = EntryType.fromCode(rawType) ?? _fail('unknown type "$rawType"');
    }

    final currency = _text(map['currency'], 'currency', 3);
    if (currency != null && !RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
      _fail('currency must be an ISO 4217 code');
    }

    final amount = _amount(map['amount'], 'amount');
    // Never trust a missing core value without asking the owner.
    if (type == null) review.add(EntryField.type);
    if (amount == null) review.add(EntryField.amount);

    return ParsedEntry(
      type: type,
      amount: amount,
      paid: _amount(map['paid'], 'paid'),
      currency: currency,
      partyName: _text(map['party_name'], 'party_name', maxTextLength),
      itemText: _text(map['item_text'], 'item_text', maxTextLength),
      quantity: _quantity(map['quantity']),
      note: _text(map['note'], 'note', maxNoteLength),
      needsReview: review,
    );
  }

  static Map<String, Object?> _map(
    Object? json,
    Set<String> keys,
    String what,
  ) {
    if (json is! Map) _fail('$what must be an object');
    final actual = json.keys.toSet();
    final missing = keys.difference(actual);
    final extra = actual.difference(keys);
    if (missing.isNotEmpty) _fail('$what is missing $missing');
    if (extra.isNotEmpty) _fail('$what has unknown keys $extra');
    return json.cast<String, Object?>();
  }

  static num? _amount(Object? value, String name) {
    if (value == null) return null;
    if (value is! num || value.isNaN || value.isInfinite) {
      _fail('$name must be a number');
    }
    if (value < 0 || value > maxAmount) _fail('$name is out of range');
    return value;
  }

  static num? _quantity(Object? value) {
    if (value == null) return null;
    if (value is! num || value.isNaN || value.isInfinite) {
      _fail('quantity must be a number');
    }
    if (value <= 0 || value > 1e6) _fail('quantity is out of range');
    return value;
  }

  static String? _text(Object? value, String name, int max) {
    if (value == null) return null;
    if (value is! String) _fail('$name must be a string');
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length > max ? trimmed.substring(0, max) : trimmed;
  }

  static Never _fail(String message) =>
      throw FormatException('Invalid parser output: $message');
}
