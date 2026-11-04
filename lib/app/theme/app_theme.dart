import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

export 'app_colors.dart';
export 'app_layout.dart';
export 'app_tokens.dart';
export 'app_typography.dart';
export 'theme_context.dart';

/// Builds [ThemeData] for a brightness and locale. This is the only place
/// that maps app colours onto Material widgets.
abstract final class AppTheme {
  static ThemeData build({
    required Brightness brightness,
    required Locale locale,
  }) {
    final colors = brightness == Brightness.dark
        ? AppColors.dark
        : AppColors.light;
    final urdu = locale.languageCode == 'ur';
    final text = buildTextTheme(colors, urdu: urdu);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.brand,
      onPrimary: colors.onBrand,
      secondary: colors.accent,
      onSecondary: colors.onBrand,
      error: colors.moneyOut,
      onError: colors.surface,
      surface: colors.canvas,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.shell,
      surfaceContainerHighest: colors.shell,
      outline: colors.hairline,
      outlineVariant: colors.hairline,
      shadow: colors.shadow,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: AppRadius.tileAll,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      textTheme: text,
      fontFamily: urdu ? AppFonts.urdu : AppFonts.sans,
      splashFactory: InkRipple.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [
        colors,
        AppTextStyles.build(colors, urdu: urdu),
      ],
      iconTheme: IconThemeData(color: colors.textPrimary, size: 22),
      dividerTheme: DividerThemeData(color: colors.hairline, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: overlayStyle(brightness),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.brand,
          foregroundColor: colors.onBrand,
          minimumSize: const Size(AppSize.button, AppSize.button),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.textPrimary,
        contentTextStyle: text.bodyMedium?.copyWith(color: colors.canvas),
        actionTextColor: colors.accent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.tileAll),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: inputBorder(colors.hairline),
        enabledBorder: inputBorder(colors.hairline),
        focusedBorder: inputBorder(colors.brand, 1.5),
      ),
    );
  }

  /// Status and navigation bar icons that stay readable on the canvas.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final iconBrightness = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: brightness,
      systemNavigationBarColor: const Color(0x00000000),
      systemNavigationBarIconBrightness: iconBrightness,
    );
  }
}
