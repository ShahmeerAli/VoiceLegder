import 'package:flutter/material.dart';

const _latinFont = 'NotoSans';
const _urduFont = 'NotoNastaliqUrdu';

/// Builds the app theme for [locale].
///
/// Nastaliq letters are tall, so Urdu text gets extra line height.
ThemeData buildTheme(Locale locale) {
  final isUrdu = locale.languageCode == 'ur';
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B6E4A)),
    fontFamily: isUrdu ? _urduFont : _latinFont,
    fontFamilyFallback: isUrdu ? const [_latinFont] : const [_urduFont],
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
  if (!isUrdu) return base;
  return base.copyWith(
    textTheme: base.textTheme.apply(heightFactor: 1.4, heightDelta: 0.2),
  );
}
