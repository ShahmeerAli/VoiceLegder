import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// "You said: …" — the transcript the entries came from.
class HeardCard extends StatelessWidget {
  const HeardCard({super.key, required this.transcript, required this.typed});

  final String transcript;
  final bool typed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: colors.shell,
        borderRadius: AppRadius.tileAll,
        border: Border.all(color: colors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            typed ? RemixIcons.keyboard_line : RemixIcons.voiceprint_line,
            size: 20,
            color: colors.accent,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  typed ? l10n.youTyped : l10n.youSaid,
                  style: context.text.labelMedium,
                ),
                const SizedBox(height: 2),
                Text(transcript, style: context.text.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
