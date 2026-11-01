import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class VoiceLedgerApp extends StatelessWidget {
  const VoiceLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // The theme depends on the script (Urdu uses Nastaliq) and on the
        // phone's light/dark setting, so it is built here.
        final brightness = MediaQuery.platformBrightnessOf(context);
        final theme = AppTheme.build(
          brightness: brightness,
          locale: Localizations.localeOf(context),
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayStyle(brightness),
          child: AnimatedTheme(data: theme, child: child!),
        );
      },
    );
  }
}
