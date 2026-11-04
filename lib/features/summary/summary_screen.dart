import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../domain/entry.dart';
import '../../domain/ledger_math.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/ledger_providers.dart';
import '../settings/settings_controller.dart';
import 'widgets/sales_by_day.dart';
import 'widgets/summary_stats.dart';

enum SummaryPeriod { day, week }

/// Totals for one day or the 7 days ending on that day.
class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key});

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  SummaryPeriod _period = SummaryPeriod.day;

  /// Start of the last day shown. Never later than today.
  DateTime _day = _today();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get _days => _period == SummaryPeriod.day ? 1 : 7;

  // Built from calendar fields, so days stay whole across clock changes.
  DateTime get _from => DateTime(_day.year, _day.month, _day.day - _days + 1);
  DateTime get _to => DateTime(_day.year, _day.month, _day.day + 1);

  void _move(int steps) => setState(() {
    final next = DateTime(_day.year, _day.month, _day.day + steps * _days);
    final today = _today();
    _day = next.isAfter(today) ? today : next;
  });

  String _rangeLabel(AppLocalizations l10n, String locale) {
    String day(DateTime d) {
      final today = _today();
      if (d == today) return l10n.today;
      if (d == DateTime(today.year, today.month, today.day - 1)) {
        return l10n.yesterday;
      }
      return DateFormat.MMMEd(locale).format(d);
    }

    if (_period == SummaryPeriod.day) return day(_day);
    final short = DateFormat.MMMd(locale);
    return '${short.format(_from)} – ${short.format(_day)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final currency = ref.watch(currencyCodeProvider);
    final entries =
        ref.watch(entriesBetweenProvider((_from, _to))).value ??
        const <LedgerEntry>[];
    final totals = DayTotals.of(entries);
    final atToday = _day == _today();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.lg,
            AppSpace.screen,
            AppSpace.xxxl,
          ),
          children: [
            AppTopBar(title: l10n.summaryTitle),
            const SizedBox(height: AppSpace.xl),
            Row(
              children: [
                SelectPill(
                  label: l10n.periodDay,
                  selected: _period == SummaryPeriod.day,
                  onTap: () => setState(() => _period = SummaryPeriod.day),
                ),
                SelectPill(
                  label: l10n.periodWeek,
                  selected: _period == SummaryPeriod.week,
                  onTap: () => setState(() => _period = SummaryPeriod.week),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                RoundIconButton(
                  icon: directional(
                    context,
                    RemixIcons.arrow_left_s_line,
                    RemixIcons.arrow_right_s_line,
                  ),
                  tooltip: l10n.previous,
                  onPressed: () => _move(-1),
                ),
                Expanded(
                  child: Text(
                    _rangeLabel(l10n, locale),
                    textAlign: TextAlign.center,
                    style: context.text.titleMedium,
                  ),
                ),
                Opacity(
                  opacity: atToday ? 0.35 : 1,
                  child: RoundIconButton(
                    icon: directional(
                      context,
                      RemixIcons.arrow_right_s_line,
                      RemixIcons.arrow_left_s_line,
                    ),
                    tooltip: l10n.next,
                    onPressed: atToday ? null : () => _move(1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xl),
            BezelCard(
              coreColor: colors.heroSurface,
              highlightColor: colors.onHero.withValues(alpha: 0.08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.sales.toUpperCase(),
                    style: context.textStyles.eyebrow.copyWith(
                      color: colors.onHeroMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  AmountText(
                    amountMinor: totals.salesMinor,
                    currencyCode: currency,
                    style: context.textStyles.amountHero.copyWith(
                      color: colors.onHero,
                    ),
                    codeStyle: context.textStyles.eyebrow.copyWith(
                      color: colors.accent,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l10n.entryCount(entries.length),
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onHeroMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            SummaryStats(totals: totals, currency: currency),
            if (_period == SummaryPeriod.week) ...[
              const SizedBox(height: AppSpace.xxl),
              EyebrowTag(text: l10n.salesByDay),
              const SizedBox(height: AppSpace.md),
              SalesByDay(
                from: _from,
                days: _days,
                entries: entries,
                currency: currency,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
