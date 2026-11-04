import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../domain/ledger_math.dart';
import '../../../l10n/app_localizations.dart';

/// Cash in, cash out, expenses and cash left, one per row so large system
/// fonts never squeeze the numbers.
class SummaryStats extends StatelessWidget {
  const SummaryStats({super.key, required this.totals, required this.currency});

  final DayTotals totals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final rows = <(String, String?, int, Color)>[
      (l10n.cashIn, l10n.cashInHint, totals.cashInMinor, colors.moneyIn),
      (l10n.cashOut, l10n.cashOutHint, totals.cashOutMinor, colors.moneyOut),
      (l10n.expenses, null, totals.expensesMinor, colors.moneyOut),
      (
        l10n.cashLeft,
        l10n.cashLeftHint,
        totals.cashInMinor - totals.cashOutMinor,
        colors.textPrimary,
      ),
    ];
    return BezelCard(
      elevated: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: AppSpace.lg,
                endIndent: AppSpace.lg,
                color: colors.hairline,
              ),
            _StatRow(row: rows[i], currency: currency),
          ],
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.row, required this.currency});

  final (String, String?, int, Color) row;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final (label, hint, amount, color) = row;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.titleMedium),
                if (hint != null) Text(hint, style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AmountText(
                amountMinor: amount,
                currencyCode: currency,
                style: context.textStyles.amount.copyWith(
                  fontSize: 22,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
