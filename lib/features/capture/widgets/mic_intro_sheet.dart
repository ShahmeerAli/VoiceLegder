import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Shown once, before Android asks for the microphone. Returns true to
/// continue, false to type instead, null if closed.
Future<bool?> showMicIntroSheet(BuildContext context) {
  return showAppSheet<bool>(
    context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final colors = context.colors;
      return SheetBody(
        title: l10n.micIntroTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(RemixIcons.mic_line, color: colors.accent),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(l10n.micIntroBody, style: context.text.bodyLarge),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(RemixIcons.shield_check_line, color: colors.accent),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    l10n.micIntroPrivacy,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xl),
            PillButton(
              label: l10n.micIntroContinue,
              icon: RemixIcons.mic_fill,
              onPressed: () => Navigator.of(context).pop(true),
              expand: true,
            ),
            const SizedBox(height: AppSpace.md),
            PillButton(
              label: l10n.typeInstead,
              icon: RemixIcons.keyboard_line,
              variant: PillVariant.quiet,
              onPressed: () => Navigator.of(context).pop(false),
              expand: true,
            ),
          ],
        ),
      );
    },
  );
}
