import '../../domain/entry.dart';
import '../../domain/parsing.dart';
import 'local_parser_words.dart';
import 'number_words.dart';

/// A small rule-based parser that runs on the phone.
///
/// Stands in for the online parser until the proxy exists (week 3), then
/// stays as the offline fallback. It understands common phrasings in
/// English, Urdu/Hindi (Latin and Urdu script), Indonesian and Swahili.
/// Whatever it is unsure about goes into `needsReview`; it never guesses
/// quietly. One utterance gives at most one entry.
class LocalEntryParser implements EntryParser {
  const LocalEntryParser();

  @override
  Future<ParseResult> parse(ParseRequest request) async =>
      parseNow(request.transcript, knownParties: request.knownParties);

  ParseResult parseNow(
    String transcript, {
    List<String> knownParties = const [],
  }) {
    final original = transcript.trim();
    final tokens = tokenize(original);
    if (tokens.isEmpty) return const ParseResult(entries: []);

    final numbers = findNumbers(tokens);
    final saleAt = findPhrase(tokens, saleWords);
    final expenseAt = findPhrase(tokens, expenseWords);
    final creditAt = findPhrase(tokens, creditWords);
    final paymentAt = findPhrase(tokens, paymentWords);
    final oweAt = findPhrase(tokens, oweWords);
    final perAt = findPhrase(tokens, perUnitWords);
    final paidAt = findPhrase(tokens, paidWords);

    final EntryType? type;
    if (creditAt != null && saleAt == null) {
      type = EntryType.creditGiven;
    } else if (paymentAt != null) {
      type = EntryType.paymentReceived;
    } else if (saleAt != null) {
      type = EntryType.sale;
    } else if (expenseAt != null) {
      type = EntryType.expense;
    } else if (oweAt != null) {
      type = EntryType.creditGiven; // "Ali owes 200"
    } else {
      type = null;
    }
    final review = <EntryField>{if (type == null) EntryField.type};

    // The amount still owed ("Ali owes 200") or paid now ("Ali paid 1300").
    final owed = type == EntryType.sale ? _numberNear(numbers, oweAt) : null;
    final paid = type == EntryType.sale && owed == null
        ? _numberNear(numbers, paidAt)
        : null;
    final rest = [
      for (final n in numbers)
        if (n != owed && n != paid) n,
    ];

    num? amount;
    num? quantity;
    NumberMention? quantityAt;
    final unit = perAt == null ? null : _unitPrice(rest, perAt);
    if (unit != null) {
      quantityAt = rest.where((n) => n != unit).firstOrNull;
      quantity = quantityAt?.value ?? 1;
      amount = quantity * unit.value;
    } else if (rest.length == 1) {
      amount = rest.single.value;
    } else if (rest.length >= 2) {
      // "2 shirts 300": the total or the price of each? Ask the owner.
      quantityAt = rest.first;
      quantity = quantityAt.value;
      amount = rest.last.value;
      review.add(EntryField.amount);
    } else if (type == EntryType.creditGiven && oweAt != null) {
      amount = _numberNear(numbers, oweAt)?.value;
    }
    if (amount == null) review.add(EntryField.amount);

    num? paidValue;
    if (amount != null && owed != null) {
      paidValue = amount - owed.value;
      if (paidValue < 0) {
        paidValue = null;
        review.add(EntryField.paid);
      }
    } else if (paid != null) {
      paidValue = paid.value;
    }
    if (review.contains(EntryField.amount) && paidValue != null) {
      review.add(EntryField.paid);
    }

    final partyAt = _findParty(tokens, original, knownParties);
    final owesSomething =
        paidValue != null && amount != null && paidValue < amount;
    if (partyAt == null && ((type?.needsParty ?? false) || owesSomething)) {
      review.add(EntryField.party);
    }

    final item = _findItem(
      tokens,
      starts: [quantityAt?.end, rest.firstOrNull?.end, saleAt ?? expenseAt],
      exclude: partyAt?.index,
    );

    return ParseResult(
      entries: [
        ParsedEntry(
          type: type,
          amount: amount,
          paid: paidValue,
          partyName: partyAt?.name,
          itemText: item,
          quantity: quantity == null || quantity <= 0 ? null : quantity,
          needsReview: review,
        ),
      ],
    );
  }

  /// The number just after a keyword ("owes 200"), else just before it
  /// ("200 baqi").
  NumberMention? _numberNear(List<NumberMention> numbers, int? at) {
    if (at == null) return null;
    for (final n in numbers) {
      if (n.start > at && n.start <= at + 3) return n;
    }
    for (final n in numbers.reversed) {
      if (n.end <= at && n.end >= at - 1) return n;
    }
    return null;
  }

  /// The price next to "each": "500 each", "har ek 500", "500 ka ek".
  NumberMention? _unitPrice(List<NumberMention> numbers, int perAt) {
    for (final n in numbers.reversed) {
      if (n.end <= perAt && n.end >= perAt - 2) return n;
    }
    for (final n in numbers) {
      if (n.start > perAt && n.start <= perAt + 3) return n;
    }
    return null;
  }

  _PartyMatch? _findParty(
    List<String> tokens,
    String original,
    List<String> known,
  ) {
    // 1. A customer already in the ledger, allowing a one-letter slip.
    for (var i = 0; i < tokens.length; i++) {
      for (final name in known) {
        final parts = tokenize(name);
        if (parts.isEmpty || i + parts.length > tokens.length) continue;
        var match = true;
        for (var j = 0; j < parts.length && match; j++) {
          final a = tokens[i + j], b = parts[j];
          match = a == b || (b.length >= 4 && editDistance(a, b) <= 1);
        }
        if (match) return _PartyMatch(name, i);
      }
    }
    // 2. A name next to a marker: "Ali ne", "Ramesh ko", "Ali owes", or a
    // capitalized name after "to" / "from".
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (!_couldBeName(token)) continue;
      final after = i + 1 < tokens.length ? tokens[i + 1] : null;
      final before = i > 0 ? tokens[i - 1] : null;
      if (markersAfterName.contains(after) ||
          (markersBeforeName.contains(before) &&
              _capitalizedIn(original, token))) {
        return _PartyMatch(_titleCase(token), i);
      }
    }
    return null;
  }

  /// Whether [token] is written with a capital letter in [original].
  bool _capitalizedIn(String original, String token) {
    for (final match in RegExp(
      r'[\p{L}\p{M}]+',
      unicode: true,
    ).allMatches(original)) {
      final word = match[0]!;
      if (word.toLowerCase() == token) return word[0] != word[0].toLowerCase();
    }
    return false;
  }

  bool _couldBeName(String token) =>
      token.length >= 2 && !isNumberWord(token) && !notNames.contains(token);

  /// A few words after [starts] that are not numbers, keywords or names:
  /// "3 shirts at 500" gives "shirts", "2000 ka maal kharida" gives "maal".
  String? _findItem(
    List<String> tokens, {
    required List<int?> starts,
    int? exclude,
  }) {
    for (final start in starts) {
      if (start == null) continue;
      var i = start;
      while (i < tokens.length &&
          (linkWords.contains(tokens[i]) ||
              keywordTokens.contains(tokens[i]))) {
        i++;
      }
      final words = <String>[];
      while (i < tokens.length && words.length < 3) {
        final t = tokens[i];
        if (i == exclude ||
            isNumberWord(t) ||
            notNames.contains(t) ||
            linkWords.contains(t)) {
          break;
        }
        words.add(t);
        i++;
      }
      if (words.isNotEmpty) return words.join(' ');
    }
    return null;
  }

  static String _titleCase(String word) =>
      word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);
}

class _PartyMatch {
  const _PartyMatch(this.name, this.index);

  final String name;
  final int index;
}

/// Index of the first token where any of [phrases] starts, or null.
int? findPhrase(List<String> tokens, List<List<String>> phrases) {
  int? best;
  for (final phrase in phrases) {
    for (var i = 0; i + phrase.length <= tokens.length; i++) {
      var match = true;
      for (var j = 0; j < phrase.length && match; j++) {
        match = tokens[i + j] == phrase[j];
      }
      if (match && (best == null || i < best)) best = i;
    }
  }
  return best;
}

/// Levenshtein distance, for matching names with small spelling slips.
int editDistance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = [
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    previous = current;
  }
  return previous[b.length];
}
