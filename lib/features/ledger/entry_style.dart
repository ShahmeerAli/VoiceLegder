import 'package:flutter/widgets.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/entry.dart';
import '../../l10n/app_localizations.dart';

/// How each kind of entry looks and is named on screen.
extension EntryTypeStyle on EntryType {
  String label(AppLocalizations l10n) => switch (this) {
    EntryType.sale => l10n.typeSale,
    EntryType.expense => l10n.typeExpense,
    EntryType.creditGiven => l10n.typeCredit,
    EntryType.paymentReceived => l10n.typePayment,
  };

  /// One-line explanation, shown when picking a type.
  String hint(AppLocalizations l10n) => switch (this) {
    EntryType.sale => l10n.typeSaleHint,
    EntryType.expense => l10n.typeExpenseHint,
    EntryType.creditGiven => l10n.typeCreditHint,
    EntryType.paymentReceived => l10n.typePaymentHint,
  };

  IconData get icon => switch (this) {
    EntryType.sale => RemixIcons.shopping_bag_3_line,
    EntryType.expense => RemixIcons.wallet_3_line,
    EntryType.creditGiven => RemixIcons.hand_coin_line,
    EntryType.paymentReceived => RemixIcons.refund_2_line,
  };

  Color color(AppColors colors) => switch (this) {
    EntryType.sale || EntryType.paymentReceived => colors.moneyIn,
    EntryType.expense => colors.moneyOut,
    EntryType.creditGiven => colors.owed,
  };
}

/// Round icon badge for an entry type.
class EntryTypeBadge extends StatelessWidget {
  const EntryTypeBadge({super.key, required this.type, this.size = 44});

  final EntryType? type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = type?.color(colors) ?? colors.textSecondary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: tint.withValues(alpha: 0.22)),
      ),
      child: Icon(
        type?.icon ?? RemixIcons.question_line,
        size: size * 0.45,
        color: tint,
      ),
    );
  }
}
