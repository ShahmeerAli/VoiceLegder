import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../domain/entry.dart';
import '../../../domain/ledger_math.dart';

/// One row per day with its sales and a simple bar. No chart library.
class SalesByDay extends StatelessWidget {
  const SalesByDay({
    super.key,
    required this.from,
    required this.days,
    required this.entries,
    required this.currency,
  });

  final DateTime from;
  final int days;
  final List<LedgerEntry> entries;
  final String currency;

  DateTime _day(int i) => DateTime(from.year, from.month, from.day + i);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayNames = DateFormat.MEd(locale);
    final sales = [for (var i = 0; i < days; i++) _salesOn(_day(i))];
    final most = sales.fold(0, (a, b) => a > b ? a : b);

    return BezelCard(
      elevated: false,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          // Newest day first, like the ledger.
          for (var i = days - 1; i >= 0; i--)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 88,
                    child: Text(
                      dayNames.format(_day(i)),
                      style: context.text.labelMedium,
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: most == 0 ? 0 : sales[i] / most,
                        child: Container(
                          height: 10,
                          decoration: ShapeDecoration(
                            color: colors.moneyIn,
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  SizedBox(
                    width: 96,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AmountText(
                        amountMinor: sales[i],
                        currencyCode: currency,
                        style: context.textStyles.amount.copyWith(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  int _salesOn(DateTime day) => DayTotals.of(
    entries.where(
      (e) =>
          e.occurredAt.year == day.year &&
          e.occurredAt.month == day.month &&
          e.occurredAt.day == day.day,
    ),
  ).salesMinor;
}
