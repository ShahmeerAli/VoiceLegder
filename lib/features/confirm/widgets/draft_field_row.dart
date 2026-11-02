import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// How much attention a field needs on the confirm card.
enum FieldAttention { none, check, missing }

/// A tappable label/value row. Fields the parser was unsure about get a
/// brass frame and a "Check this" note; missing required ones say so.
class DraftFieldRow extends StatelessWidget {
  const DraftFieldRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.attention = FieldAttention.none,
  });

  final String label;

  /// Null shows a muted "Add" prompt.
  final String? value;
  final VoidCallback onTap;
  final FieldAttention attention;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final flagged = attention != FieldAttention.none;
    final note = switch (attention) {
      FieldAttention.check => l10n.checkThis,
      FieldAttention.missing => l10n.needed,
      FieldAttention.none => null,
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: Material(
        color: flagged ? colors.owed.withValues(alpha: 0.08) : colors.shell,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.tileAll,
          side: BorderSide(
            color: flagged ? colors.owed : colors.hairline,
            width: flagged ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(label, style: context.text.labelMedium),
                        Text(
                          value ?? l10n.tapToAdd,
                          style: value == null
                              ? context.text.bodyLarge?.copyWith(
                                  color: colors.textSecondary,
                                )
                              : context.text.titleMedium,
                        ),
                        if (note != null)
                          Text(
                            note,
                            style: context.text.labelMedium?.copyWith(
                              color: colors.owed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    RemixIcons.pencil_line,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The big amount at the top of a draft card. Tap to change.
class DraftAmount extends StatelessWidget {
  const DraftAmount({
    super.key,
    required this.amountMinor,
    required this.currency,
    required this.attention,
    required this.onTap,
  });

  final int? amountMinor;
  final String currency;
  final FieldAttention attention;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final flagged = attention != FieldAttention.none;
    return Semantics(
      button: true,
      label: l10n.fieldAmount,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.tileAll,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.tileAll,
            border: Border.all(
              color: colors.owed.withValues(alpha: flagged ? 1 : 0),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (amountMinor == null)
                Text(
                  l10n.addAmount,
                  style: context.text.headlineSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              else
                AmountText(
                  amountMinor: amountMinor!,
                  currencyCode: currency,
                  style: context.textStyles.amount.copyWith(fontSize: 44),
                ),
              if (flagged)
                Text(
                  attention == FieldAttention.check
                      ? l10n.checkThis
                      : l10n.needed,
                  style: context.text.labelMedium?.copyWith(
                    color: colors.owed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
