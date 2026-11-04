import 'money.dart' show normalizeDigits;

/// International calling codes for the markets in `currencies.dart`.
const _callingCodes = {
  'PK': '92', 'IN': '91', 'BD': '880', 'NP': '977', 'LK': '94', //
  'ID': '62', 'MY': '60', 'PH': '63', 'VN': '84', 'TH': '66', //
  'KE': '254', 'TZ': '255', 'UG': '256', 'NG': '234', 'GH': '233', //
  'ZA': '27', 'EG': '20', 'MA': '212', 'SA': '966', 'AE': '971', //
  'TR': '90', 'MX': '52', 'BR': '55', 'CO': '57', 'PE': '51', //
  'US': '1', 'GB': '44', 'DE': '49', 'FR': '33', 'ES': '34', 'IT': '39', //
};

/// The number WhatsApp links need: country code and number, digits only
/// (for example "923001234567").
///
/// Accepts "+92 300 1234567", "0092…", and local numbers like
/// "0300-1234567", which get [region]'s calling code. Returns null when the
/// number cannot be turned into a full international number.
String? whatsAppNumber(String phone, String? region) {
  var text = normalizeDigits(phone).replaceAll(RegExp(r'[\s\-().]'), '');
  if (text.isEmpty) return null;

  String digits;
  if (text.startsWith('+')) {
    digits = text.substring(1);
  } else if (text.startsWith('00')) {
    digits = text.substring(2);
  } else {
    final code = _callingCodes[region?.toUpperCase()];
    if (code == null) return null;
    if (text.startsWith('0')) {
      // Local trunk prefix: 0300… becomes 92300…
      digits = code + text.replaceFirst(RegExp('^0+'), '');
    } else if (text.startsWith(code) && text.length >= 11) {
      // Already written with the country code, just without the "+".
      digits = text;
    } else {
      digits = code + text;
    }
  }
  // E.164 numbers have at most 15 digits; shorter than 8 is not a phone.
  if (!RegExp(r'^[1-9]\d{7,14}$').hasMatch(digits)) return null;
  return digits;
}
