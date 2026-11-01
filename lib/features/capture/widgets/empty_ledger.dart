import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Shown in place of the entry list until the first entry is saved.
class EmptyLedger extends StatelessWidget {
  const EmptyLedger({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return BezelCard(
      elevated: false,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.xl,
        vertical: AppSpace.xxl,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.shell,
              shape: BoxShape.circle,
              border: Border.all(color: colors.hairline),
            ),
            child: Icon(
              RemixIcons.book_open_line,
              size: 26,
              color: colors.accent,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            l10n.noEntriesYet,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            decoration: ShapeDecoration(
              color: colors.canvas,
              shape: StadiumBorder(side: BorderSide(color: colors.hairline)),
            ),
            child: Text(
              l10n.exampleHint,
              textAlign: TextAlign.center,
              style: context.text.labelMedium?.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
