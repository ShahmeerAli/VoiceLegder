import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../core/money.dart';
import '../../../domain/entry.dart';
import '../../../domain/entry_draft.dart';
import '../../../domain/parsing.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/entry_style.dart';
import '../draft_editors.dart';
import 'draft_field_row.dart';

/// One entry to check: kind, amount, customer, paid now, item, quantity.
/// Tap any field to change it.
class DraftCard extends StatelessWidget {
  const DraftCard({
    super.key,
    required this.draft,
    required this.currency,
    required this.editors,
    required this.onChanged,
    required this.onDiscard,
  });

  final EntryDraft draft;
  final String currency;
  final DraftEditors editors;
  final ValueChanged<EntryDraft> onChanged;
  final VoidCallback onDiscard;

  Future<void> _edit(Future<EntryDraft?> Function(EntryDraft) editor) async {
    final changed = await editor(draft);
    if (changed != null) onChanged(changed);
  }

  FieldAttention _attention(EntryField field, {bool missing = false}) {
    if (missing) return FieldAttention.missing;
    return draft.isUncertain(field)
        ? FieldAttention.check
        : FieldAttention.none;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final problems = draft.problems;
    final type = draft.type;
    String money(int minor) => Money.format(minor, currency, locale);

    return BezelCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _TypeButton(
                    type: type,
                    attention: _attention(
                      EntryField.type,
                      missing: problems.contains(DraftProblem.missingType),
                    ),
                    onTap: () => _edit(editors.type),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                RoundIconButton(
                  icon: RemixIcons.close_line,
                  tooltip: l10n.discard,
                  onPressed: onDiscard,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            DraftAmount(
              amountMinor: draft.amountMinor,
              currency: currency,
              attention: _attention(
                EntryField.amount,
                missing: problems.contains(DraftProblem.missingAmount),
              ),
              onTap: () => _edit(editors.amount),
            ),
            DraftFieldRow(
              label: type == EntryType.expense
                  ? l10n.fieldPaidTo
                  : l10n.fieldCustomer,
              value: draft.partyName,
              attention: _attention(
                EntryField.party,
                missing: problems.contains(DraftProblem.missingParty),
              ),
              onTap: () => _edit(editors.party),
            ),
            if (type == null || type.hasPaidAmount)
              DraftFieldRow(
                label: l10n.fieldPaid,
                value: draft.effectivePaidMinor == null
                    ? null
                    : money(draft.effectivePaidMinor!),
                attention: _attention(
                  EntryField.paid,
                  missing: problems.contains(DraftProblem.paidTooHigh),
                ),
                onTap: () => _edit(editors.paid),
              ),
            if (type != EntryType.paymentReceived) ...[
              DraftFieldRow(
                label: l10n.fieldItem,
                value: draft.itemText,
                attention: _attention(EntryField.item),
                onTap: () => _edit(editors.item),
              ),
              DraftFieldRow(
                label: l10n.fieldQuantity,
                value: draft.quantity == null
                    ? null
                    : NumberFormat.decimalPattern(
                        locale,
                      ).format(draft.quantity),
                attention: _attention(EntryField.quantity),
                onTap: () => _edit(editors.quantity),
              ),
            ],
            if (draft.owedMinor > 0 && draft.amountMinor != null) ...[
              const SizedBox(height: AppSpace.md),
              Text(
                draft.partyName == null
                    ? l10n.stillOwed(money(draft.owedMinor))
                    : l10n.partyOwes(draft.partyName!, money(draft.owedMinor)),
                style: context.text.titleSmall?.copyWith(color: colors.owed),
              ),
            ],
            for (final problem in problems) ...[
              const SizedBox(height: AppSpace.sm),
              Row(
                children: [
                  Icon(
                    RemixIcons.error_warning_line,
                    size: 16,
                    color: colors.moneyOut,
                  ),
                  const SizedBox(width: AppSpace.xs + 2),
                  Expanded(
                    child: Text(
                      _problemText(l10n, problem),
                      style: context.text.bodySmall?.copyWith(
                        color: colors.moneyOut,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _problemText(AppLocalizations l10n, DraftProblem problem) =>
      switch (problem) {
        DraftProblem.missingType => l10n.problemType,
        DraftProblem.missingAmount => l10n.problemAmount,
        DraftProblem.paidTooHigh => l10n.problemPaid,
        DraftProblem.missingParty => l10n.problemParty,
      };
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.type,
    required this.attention,
    required this.onTap,
  });

  final EntryType? type;
  final FieldAttention attention;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final flagged = attention != FieldAttention.none;
    return Material(
      color: flagged ? colors.owed.withValues(alpha: 0.08) : colors.shell,
      shape: StadiumBorder(
        side: BorderSide(
          color: flagged ? colors.owed : colors.hairline,
          width: flagged ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xs),
          child: Row(
            children: [
              EntryTypeBadge(type: type, size: 40),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  type?.label(l10n) ?? l10n.chooseType,
                  style: context.text.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpace.md),
                child: Icon(
                  RemixIcons.arrow_down_s_line,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
