import 'package:flutter/material.dart';

/// Raw colour values. Widgets must not use these directly: read colours
/// through `context.colors` ([AppColors]) so light and dark both work.
abstract final class AppPalette {
  // Day: warm ivory paper and espresso ink.
  static const ivory = Color(0xFFF6F1E8);
  static const ivoryShell = Color(0xFFECE5D8);
  static const paper = Color(0xFFFFFDF8);
  static const ink = Color(0xFF1C1A17);
  static const inkSoft = Color(0xFF57514A);
  static const inkFaint = Color(0xFF8C8478);

  // Night: warm charcoal, never pure black.
  static const night = Color(0xFF0F0E0C);
  static const nightShell = Color(0xFF1A1815);
  static const nightSurface = Color(0xFF221F1B);
  static const moon = Color(0xFFF3EDE2);
  static const moonSoft = Color(0xFFB9B0A2);
  static const moonFaint = Color(0xFF7D766B);

  // Brand: ledger emerald with brass details.
  static const emerald = Color(0xFF0F3D2E);
  static const emeraldDeep = Color(0xFF0B2E23);
  static const emeraldNight = Color(0xFF133A2D);
  static const brass = Color(0xFFB08D57);
  static const brassDeep = Color(0xFF7D5F2E);
  static const champagne = Color(0xFFD9BE8A);

  // Money signals. Day values pass 4.5:1 on paper; night values on night.
  static const moneyIn = Color(0xFF1F6B4A);
  static const moneyInLight = Color(0xFF7FCBA4);
  static const moneyOut = Color(0xFFA4402F);
  static const moneyOutLight = Color(0xFFF0998A);
  static const owed = brassDeep;
  static const owedLight = Color(0xFFE2C48E);
}

/// Semantic colours for the app. Access with `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.shell,
    required this.hairline,
    required this.surface,
    required this.surfaceHighlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.brand,
    required this.onBrand,
    required this.accent,
    required this.heroSurface,
    required this.onHero,
    required this.onHeroMuted,
    required this.moneyIn,
    required this.moneyOut,
    required this.owed,
    required this.heroMoneyIn,
    required this.heroMoneyOut,
    required this.heroOwed,
    required this.shadow,
  });

  /// Screen background.
  final Color canvas;

  /// Outer tray of a bezel card (the "aluminium" around the glass).
  final Color shell;

  /// Hairline borders and dividers.
  final Color hairline;

  /// Inner face of cards, sheets and inputs.
  final Color surface;

  /// Thin bevel highlight on the edge of inner surfaces.
  final Color surfaceHighlight;

  final Color textPrimary;
  final Color textSecondary;

  /// Decorative or large text only; too light for small body text.
  final Color textTertiary;

  /// Primary actions: the mic button, primary pills.
  final Color brand;
  final Color onBrand;

  /// Brass details: rings, dividers, small marks. Not for small text.
  final Color accent;

  /// The dark "card" that holds today's totals.
  final Color heroSurface;
  final Color onHero;
  final Color onHeroMuted;

  final Color moneyIn;
  final Color moneyOut;
  final Color owed;

  /// Money signals tuned for use on [heroSurface].
  final Color heroMoneyIn;
  final Color heroMoneyOut;
  final Color heroOwed;

  /// Base colour for soft, diffused shadows.
  final Color shadow;

  static const light = AppColors(
    canvas: AppPalette.ivory,
    shell: AppPalette.ivoryShell,
    hairline: Color(0x141C1A17),
    surface: AppPalette.paper,
    surfaceHighlight: Color(0xB3FFFFFF),
    textPrimary: AppPalette.ink,
    textSecondary: AppPalette.inkSoft,
    textTertiary: AppPalette.inkFaint,
    brand: AppPalette.emerald,
    onBrand: AppPalette.paper,
    accent: AppPalette.brass,
    heroSurface: AppPalette.emeraldDeep,
    onHero: AppPalette.paper,
    onHeroMuted: Color(0xB3FFFDF8),
    moneyIn: AppPalette.moneyIn,
    moneyOut: AppPalette.moneyOut,
    owed: AppPalette.owed,
    heroMoneyIn: AppPalette.moneyInLight,
    heroMoneyOut: AppPalette.moneyOutLight,
    heroOwed: AppPalette.owedLight,
    shadow: Color(0xFF3B2F1E),
  );

  static const dark = AppColors(
    canvas: AppPalette.night,
    shell: AppPalette.nightShell,
    hairline: Color(0x1AF3EDE2),
    surface: AppPalette.nightSurface,
    surfaceHighlight: Color(0x14FFFFFF),
    textPrimary: AppPalette.moon,
    textSecondary: AppPalette.moonSoft,
    textTertiary: AppPalette.moonFaint,
    brand: AppPalette.champagne,
    onBrand: AppPalette.night,
    accent: AppPalette.brass,
    heroSurface: AppPalette.emeraldNight,
    onHero: AppPalette.moon,
    onHeroMuted: Color(0xB3F3EDE2),
    moneyIn: AppPalette.moneyInLight,
    moneyOut: AppPalette.moneyOutLight,
    owed: AppPalette.owedLight,
    heroMoneyIn: AppPalette.moneyInLight,
    heroMoneyOut: AppPalette.moneyOutLight,
    heroOwed: AppPalette.owedLight,
    shadow: Color(0xFF000000),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? shell,
    Color? hairline,
    Color? surface,
    Color? surfaceHighlight,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? brand,
    Color? onBrand,
    Color? accent,
    Color? heroSurface,
    Color? onHero,
    Color? onHeroMuted,
    Color? moneyIn,
    Color? moneyOut,
    Color? owed,
    Color? heroMoneyIn,
    Color? heroMoneyOut,
    Color? heroOwed,
    Color? shadow,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      shell: shell ?? this.shell,
      hairline: hairline ?? this.hairline,
      surface: surface ?? this.surface,
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      accent: accent ?? this.accent,
      heroSurface: heroSurface ?? this.heroSurface,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
      moneyIn: moneyIn ?? this.moneyIn,
      moneyOut: moneyOut ?? this.moneyOut,
      owed: owed ?? this.owed,
      heroMoneyIn: heroMoneyIn ?? this.heroMoneyIn,
      heroMoneyOut: heroMoneyOut ?? this.heroMoneyOut,
      heroOwed: heroOwed ?? this.heroOwed,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: mix(canvas, other.canvas),
      shell: mix(shell, other.shell),
      hairline: mix(hairline, other.hairline),
      surface: mix(surface, other.surface),
      surfaceHighlight: mix(surfaceHighlight, other.surfaceHighlight),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      brand: mix(brand, other.brand),
      onBrand: mix(onBrand, other.onBrand),
      accent: mix(accent, other.accent),
      heroSurface: mix(heroSurface, other.heroSurface),
      onHero: mix(onHero, other.onHero),
      onHeroMuted: mix(onHeroMuted, other.onHeroMuted),
      moneyIn: mix(moneyIn, other.moneyIn),
      moneyOut: mix(moneyOut, other.moneyOut),
      owed: mix(owed, other.owed),
      heroMoneyIn: mix(heroMoneyIn, other.heroMoneyIn),
      heroMoneyOut: mix(heroMoneyOut, other.heroMoneyOut),
      heroOwed: mix(heroOwed, other.heroOwed),
      shadow: mix(shadow, other.shadow),
    );
  }
}
