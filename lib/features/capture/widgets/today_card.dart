import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// The dark emerald card with today's sales and the three money signals.
class TodayCard extends StatelessWidget {
  const TodayCard({
    super.key,
    required this.currencyCode,
    required this.salesMinor,
    required this.cashInMinor,
    required this.expensesMinor,
    required this.owedMinor,
  });

  final String currencyCode;
  final int salesMinor;
  final int cashInMinor;
  final int expensesMinor;
  final int owedMinor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final styles = context.textStyles;
    // With very large system fonts, stack the stats instead of squeezing them.
    final stack = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    final stats = [
      _Stat(
        label: l10n.cashIn,
        amountMinor: cashInMinor,
        currencyCode: currencyCode,
        dot: colors.heroMoneyIn,
      ),
      _Stat(
        label: l10n.expenses,
        amountMinor: expensesMinor,
        currencyCode: currencyCode,
        dot: colors.heroMoneyOut,
      ),
      _Stat(
        label: l10n.owedToYou,
        amountMinor: owedMinor,
        currencyCode: currencyCode,
        dot: colors.heroOwed,
      ),
    ];

    return BezelCard(
      coreColor: colors.heroSurface,
      highlightColor: colors.onHero.withValues(alpha: 0.08),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.xl,
        AppSpace.xl,
        AppSpace.xl + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todayTotal.toUpperCase(),
            style: styles.eyebrow.copyWith(color: colors.onHeroMuted),
          ),
          const SizedBox(height: AppSpace.lg),
          AmountText(
            amountMinor: salesMinor,
            currencyCode: currencyCode,
            style: styles.amountHero.copyWith(color: colors.onHero),
            codeStyle: styles.eyebrow.copyWith(color: colors.accent),
          ),
          const SizedBox(height: AppSpace.xl),
          Container(height: 1, color: colors.accent.withValues(alpha: 0.35)),
          const SizedBox(height: AppSpace.lg + 2),
          if (stack)
            for (final stat in stats)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: stat,
              )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.md),
                  Expanded(child: stats[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.amountMinor,
    required this.currencyCode,
    required this.dot,
  });

  final String label;
  final int amountMinor;
  final String currencyCode;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpace.sm - 2),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium?.copyWith(
                  color: colors.onHeroMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xs + 2),
        AmountText(
          amountMinor: amountMinor,
          currencyCode: currencyCode,
          style: context.textStyles.amount.copyWith(
            color: colors.onHero,
            fontSize: 24,
          ),
          codeStyle: context.textStyles.eyebrow.copyWith(
            color: colors.onHeroMuted,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}
