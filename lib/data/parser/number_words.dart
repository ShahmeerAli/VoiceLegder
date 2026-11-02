import '../../core/money.dart';

/// A number found in a transcript, covering tokens `[start, end)`.
class NumberMention {
  const NumberMention(this.value, this.start, this.end);

  final num value;
  final int start;
  final int end;

  @override
  String toString() => 'NumberMention($value @ $start..$end)';
}

/// Splits a transcript into lowercase word tokens. Digits are normalized,
/// "1,500" becomes "1500" and "5k" becomes "5 k".
List<String> tokenize(String text) {
  var normalized = normalizeDigits(text.toLowerCase())
      .replaceAllMapped(RegExp(r'(\d),(?=\d{3}\b)'), (m) => m[1]!)
      .replaceAllMapped(RegExp(r'(\d)(\p{L})', unicode: true), (m) {
        return '${m[1]} ${m[2]}';
      })
      .replaceAllMapped(RegExp(r'(\p{L})(\d)', unicode: true), (m) {
        return '${m[1]} ${m[2]}';
      });
  normalized = normalized.replaceAll(RegExp(r'(?<!\d)\.|\.(?!\d)'), ' ');
  return RegExp(
    r'[\p{L}\p{M}\d.]+',
    unicode: true,
  ).allMatches(normalized).map((m) => m[0]!).toList();
}

// Spoken numbers in the launch markets. Order of words follows English,
// Urdu/Hindi and Indonesian ("two thousand five hundred", "do hazaar",
// "dua ribu"). Swahili puts the multiplier first ("elfu tano"), see below.
const _units = <String, int>{
  // English
  'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6,
  'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'eleven': 11, 'twelve': 12,
  'thirteen': 13, 'fourteen': 14, 'fifteen': 15, 'sixteen': 16,
  'seventeen': 17, 'eighteen': 18, 'nineteen': 19, 'twenty': 20,
  'thirty': 30, 'forty': 40, 'fifty': 50, 'sixty': 60, 'seventy': 70,
  'eighty': 80, 'ninety': 90,
  // Urdu / Hindi in Latin letters
  'ek': 1, 'do': 2, 'teen': 3, 'char': 4, 'chaar': 4, 'paanch': 5,
  'panch': 5, 'chhe': 6, 'chay': 6, 'che': 6, 'saat': 7, 'aath': 8,
  'nau': 9, 'das': 10, 'bees': 20, 'tees': 30, 'chalees': 40,
  'pachas': 50, 'pachaas': 50, 'sath': 60, 'assi': 80,
  // Urdu script
  'ایک': 1, 'دو': 2, 'تین': 3, 'چار': 4, 'پانچ': 5, 'چھ': 6, 'سات': 7,
  'آٹھ': 8, 'نو': 9, 'دس': 10, 'بیس': 20, 'پچاس': 50,
  // Indonesian / Malay
  'satu': 1, 'dua': 2, 'tiga': 3, 'empat': 4, 'lima': 5, 'enam': 6,
  'tujuh': 7, 'delapan': 8, 'sembilan': 9, 'sepuluh': 10, 'seratus': 100,
  'seribu': 1000, 'sejuta': 1000000,
  // Swahili, with common noun-class forms ("viatu viwili" = two shoes)
  'moja': 1, 'mbili': 2, 'tatu': 3, 'nne': 4, 'tano': 5, 'sita': 6,
  'saba': 7, 'nane': 8, 'tisa': 9, 'kumi': 10, 'ishirini': 20,
  'thelathini': 30, 'arobaini': 40, 'hamsini': 50, 'viwili': 2,
  'wawili': 2, 'vitatu': 3, 'watatu': 3, 'vinne': 4, 'wanne': 4,
  'vitano': 5, 'watano': 5,
};

const _hundreds = {'hundred', 'sau', 'سو', 'ratus'};

const _large = <String, int>{
  'thousand': 1000,
  'k': 1000,
  'hazar': 1000,
  'hazaar': 1000,
  'ہزار': 1000,
  'ribu': 1000,
  'lakh': 100000,
  'lac': 100000,
  'لاکھ': 100000,
  'million': 1000000,
  'juta': 1000000,
  'crore': 10000000,
  'کروڑ': 10000000,
};

/// Swahili multipliers that come before the count: "elfu tano" = 5000.
const _prefixMultipliers = <String, int>{
  'mia': 100,
  'elfu': 1000,
  'laki': 100000,
  'milioni': 1000000,
};

/// Words that are numbers only when a multiplier follows ("do hazaar"),
/// because alone they are common words ("do", the name "Sita").
const _ambiguous = {'do', 'sita', 'nau', 'che'};

num? _digits(String token) =>
    RegExp(r'^\d+(\.\d+)?$').hasMatch(token) ? num.parse(token) : null;

bool _isMultiplier(String? t) =>
    t != null && (_hundreds.contains(t) || _large.containsKey(t));

/// True if [token] can start or continue a spoken number.
bool isNumberWord(String token) =>
    _digits(token) != null ||
    _units.containsKey(token) ||
    _hundreds.contains(token) ||
    _large.containsKey(token) ||
    _prefixMultipliers.containsKey(token);

/// Finds every number in [tokens], joining spoken words into one value.
List<NumberMention> findNumbers(List<String> tokens) {
  final mentions = <NumberMention>[];
  var i = 0;
  while (i < tokens.length) {
    final first = tokens[i];
    final standalone =
        _digits(first) != null ||
        _prefixMultipliers.containsKey(first) ||
        _hundreds.contains(first) ||
        (_large.containsKey(first) && first != 'k') ||
        (_units.containsKey(first) && !_ambiguous.contains(first));
    final multiplied =
        _units.containsKey(first) &&
        _isMultiplier(i + 1 < tokens.length ? tokens[i + 1] : null);
    if (!standalone && !multiplied) {
      i++;
      continue;
    }

    final start = i;
    num total = 0, current = 0;
    String? last; // 'unit', 'tens', 'mult'
    while (i < tokens.length) {
      final t = tokens[i];
      final digit = _digits(t);
      final unit = _units[t];
      if (digit != null) {
        if (last != null && last != 'mult') break;
        current += digit;
        last = 'unit';
      } else if (unit != null) {
        final joinsTens = last == 'tens' && unit < 10;
        if (last != null && last != 'mult' && !joinsTens) break;
        if (_ambiguous.contains(t) &&
            last == null &&
            !_isMultiplier(i + 1 < tokens.length ? tokens[i + 1] : null)) {
          break;
        }
        current += unit;
        last = unit >= 20 && unit < 100 && unit % 10 == 0 ? 'tens' : 'unit';
      } else if (_hundreds.contains(t)) {
        current = (current == 0 ? 1 : current) * 100;
        last = 'mult';
      } else if (_large.containsKey(t)) {
        if (last == null && t == 'k') break;
        total += (current == 0 ? 1 : current) * _large[t]!;
        current = 0;
        last = 'mult';
      } else if (_prefixMultipliers.containsKey(t)) {
        if (last != null && last != 'mult') break;
        final next = i + 1 < tokens.length ? _units[tokens[i + 1]] : null;
        current += _prefixMultipliers[t]! * (next ?? 1);
        if (next != null) i++;
        last = 'mult';
      } else {
        break;
      }
      i++;
    }
    if (i == start) {
      i++;
      continue;
    }
    mentions.add(NumberMention(total + current, start, i));
  }
  return mentions;
}
