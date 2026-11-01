import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppFonts {
  static const sans = 'PlusJakartaSans';
  static const serif = 'InstrumentSerif';
  static const urdu = 'NotoNastaliqUrdu';
}

/// Builds the Material text theme.
///
/// Urdu uses Nastaliq: taller lines, a slightly larger size, and no letter
/// spacing (spacing breaks the joined letters).
TextTheme buildTextTheme(AppColors colors, {required bool urdu}) {
  final family = urdu ? AppFonts.urdu : AppFonts.sans;
  final fallback = urdu ? const [AppFonts.sans] : const [AppFonts.urdu];

  TextStyle style(
    double size,
    FontWeight weight, {
    double tracking = 0,
    double height = 1.3,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: urdu ? size * 1.08 : size,
      fontWeight: weight,
      letterSpacing: urdu ? 0 : tracking,
      height: urdu ? height + 0.6 : height,
      color: color ?? colors.textPrimary,
    );
  }

  return TextTheme(
    headlineLarge: style(32, FontWeight.w600, tracking: -0.9, height: 1.15),
    headlineMedium: style(26, FontWeight.w600, tracking: -0.6, height: 1.2),
    headlineSmall: style(22, FontWeight.w600, tracking: -0.4, height: 1.25),
    titleLarge: style(20, FontWeight.w600, tracking: -0.3),
    titleMedium: style(16, FontWeight.w600, tracking: -0.1),
    titleSmall: style(14, FontWeight.w600),
    bodyLarge: style(16, FontWeight.w400, height: 1.5),
    bodyMedium: style(14, FontWeight.w400, height: 1.5),
    bodySmall: style(
      13,
      FontWeight.w400,
      height: 1.45,
      color: colors.textSecondary,
    ),
    labelLarge: style(15, FontWeight.w600, tracking: 0.1),
    labelMedium: style(13, FontWeight.w500, color: colors.textSecondary),
    labelSmall: style(
      11,
      FontWeight.w600,
      tracking: 2.0,
      color: colors.textSecondary,
    ),
  );
}

/// App-specific text styles that Material has no slot for.
/// Access with `context.textStyles`.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.amountHero,
    required this.amount,
    required this.eyebrow,
  });

  factory AppTextStyles.build(AppColors colors, {required bool urdu}) {
    return AppTextStyles(
      // Digits are Latin in every launch language, so amounts keep the serif.
      amountHero: TextStyle(
        fontFamily: AppFonts.serif,
        fontSize: 68,
        height: 1.0,
        letterSpacing: -1.5,
        color: colors.textPrimary,
      ),
      amount: TextStyle(
        fontFamily: AppFonts.serif,
        fontSize: 28,
        height: 1.1,
        letterSpacing: -0.4,
        color: colors.textPrimary,
      ),
      eyebrow: TextStyle(
        fontFamily: urdu ? AppFonts.urdu : AppFonts.sans,
        fontFamilyFallback: urdu
            ? const [AppFonts.sans]
            : const [AppFonts.urdu],
        fontSize: urdu ? 13 : 11,
        fontWeight: FontWeight.w600,
        letterSpacing: urdu ? 0 : 2.0,
        height: urdu ? 1.9 : 1.3,
        color: colors.textSecondary,
      ),
    );
  }

  /// Today's total. Serif numerals read as "ledger" and stay large.
  final TextStyle amountHero;

  /// Amounts in stats and list rows.
  final TextStyle amount;

  /// Small spaced capitals above headings and inside tags.
  final TextStyle eyebrow;

  @override
  AppTextStyles copyWith({
    TextStyle? amountHero,
    TextStyle? amount,
    TextStyle? eyebrow,
  }) {
    return AppTextStyles(
      amountHero: amountHero ?? this.amountHero,
      amount: amount ?? this.amount,
      eyebrow: eyebrow ?? this.eyebrow,
    );
  }

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(
      amountHero: TextStyle.lerp(amountHero, other.amountHero, t)!,
      amount: TextStyle.lerp(amount, other.amount, t)!,
      eyebrow: TextStyle.lerp(eyebrow, other.eyebrow, t)!,
    );
  }
}
