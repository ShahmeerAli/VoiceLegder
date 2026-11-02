import 'dart:math' as math;

import 'package:intl/intl.dart' show NumberFormat;

/// Money is stored as whole minor units (paisa, cents) plus an ISO 4217 code.
/// These helpers convert between what people say (major units, "500") and
/// what we store (minor units, 50000 for PKR).
abstract final class Money {
  /// Digits after the decimal point for [currencyCode] (2 for PKR, 0 for JPY).
  static int digits(String currencyCode) =>
      NumberFormat.simpleCurrency(name: currencyCode).decimalDigits ?? 2;

  /// Converts a spoken or typed amount to minor units, rounding half up.
  static int toMinor(num major, String currencyCode) =>
      (major * math.pow(10, digits(currencyCode))).round();

  static num toMajor(int minor, String currencyCode) {
    final value = minor / math.pow(10, digits(currencyCode));
    return value == value.truncate() ? value.truncate() : value;
  }

  /// Plain number for text fields and messages: "1500" or "12.5".
  static String plain(int minor, String currencyCode) =>
      toMajor(minor, currencyCode).toString();

  /// Grouped number for the screen, for example "1,500" or "12.5".
  static String format(int minor, String currencyCode, String locale) =>
      NumberFormat.decimalPattern(locale).format(toMajor(minor, currencyCode));

  /// Reads what the owner typed: "1500", "1,500", "12.50", "۵۰۰".
  /// Returns null when it is not a usable amount.
  static num? parseInput(String input) {
    final text = normalizeDigits(
      input,
    ).replaceAll(RegExp(r'[\s,_]'), '').replaceAll('٫', '.');
    if (text.isEmpty) return null;
    final value = num.tryParse(text);
    if (value == null || value.isNaN || value.isInfinite || value < 0) {
      return null;
    }
    return value;
  }
}

/// Turns Arabic-Indic and Persian/Urdu digits into ASCII digits.
String normalizeDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
    } else if (rune >= 0x0966 && rune <= 0x096F) {
      // Devanagari, for Hindi recognizers.
      buffer.writeCharCode(0x30 + rune - 0x0966);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}
