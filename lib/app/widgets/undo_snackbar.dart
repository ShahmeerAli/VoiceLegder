import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// How long the owner can undo a save or delete.
const undoWindow = Duration(seconds: 10);

/// Shows a message with an Undo button for [undoWindow]. Uses the app-wide
/// messenger, so it stays visible after the current screen closes.
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  final colors = context.colors;
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: undoWindow,
        // With an action, snack bars stay until tapped unless told otherwise.
        persist: false,
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.heroSurface,
        shape: const StadiumBorder(),
        width: _barWidth(context),
        margin: _barWidth(context) == null
            ? const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.lg,
              )
            : null,
        content: Text(
          message,
          style: context.text.bodyMedium?.copyWith(color: colors.onHero),
        ),
        action: SnackBarAction(
          label: l10n.undo,
          textColor: colors.heroOwed,
          onPressed: onUndo,
        ),
      ),
    );
}

/// A short message without an action, e.g. an error.
void showMessage(BuildContext context, String message) {
  final colors = context.colors;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: _barWidth(context),
        backgroundColor: colors.heroSurface,
        shape: const StadiumBorder(),
        content: Text(
          message,
          style: context.text.bodyMedium?.copyWith(color: colors.onHero),
        ),
      ),
    );
}

/// On wide screens a message bar keeps the content column's width instead
/// of stretching across the screen. Null means "use the side margins".
double? _barWidth(BuildContext context) =>
    AppLayout.usableWidth(context) > AppLayout.column + 2 * AppSpace.lg
    ? AppLayout.column
    : null;
