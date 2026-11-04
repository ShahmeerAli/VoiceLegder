import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../core/money.dart';
import '../../../domain/entry.dart';
import '../../../l10n/app_localizations.dart';
import '../entry_style.dart';

/// One ledger line. Swipe either way (or use the accessibility action) to
/// delete; deletion can be undone.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.onDelete});

  final LedgerEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final typeLabel = entry.type.label(l10n);
    final title = entry.itemText ?? entry.party?.name ?? typeLabel;
    final details = [
      if (title != typeLabel) typeLabel,
      if (entry.party != null && title != entry.party!.name) entry.party!.name,
      DateFormat.jm(locale).format(entry.occurredAt),
    ].join(' · ');
    final unpaid = entry.unpaidMinor;

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.delete): onDelete,
      },
      child: Dismissible(
        key: ValueKey(entry.id),
        onDismissed: (_) => onDelete(),
        background: _DeleteBackground(alignStart: true),
        secondaryBackground: _DeleteBackground(alignStart: false),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            child: Row(
              children: [
                EntryTypeBadge(type: entry.type),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Flexible(
                  // Hug the end edge, also on wide tablet cards.
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AmountText(
                          amountMinor: entry.amountMinor,
                          currencyCode: entry.currency,
                          style: context.textStyles.amount.copyWith(
                            fontSize: 22,
                            color: entry.type.color(colors),
                          ),
                        ),
                        if (unpaid > 0)
                          Text(
                            l10n.owesAmount(
                              Money.format(unpaid, entry.currency, locale),
                            ),
                            style: context.text.labelMedium?.copyWith(
                              color: colors.owed,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground({required this.alignStart});

  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.moneyOut.withValues(alpha: 0.12),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
      alignment: alignStart
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Icon(RemixIcons.delete_bin_line, color: colors.moneyOut),
    );
  }
}

/// A rounded group of entry tiles separated by hairlines.
class EntryGroup extends StatelessWidget {
  const EntryGroup({super.key, required this.entries, required this.onDelete});

  final List<LedgerEntry> entries;
  final void Function(LedgerEntry entry) onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BezelCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadius.bezelInnerAll,
        child: Column(
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: AppSpace.lg,
                  endIndent: AppSpace.lg,
                  color: colors.hairline,
                ),
              EntryTile(
                entry: entries[i],
                onDelete: () => onDelete(entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
