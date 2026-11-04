import 'package:flutter/widgets.dart';

import '../../core/money.dart';
import '../theme/app_theme.dart';

/// Shows money as a small currency code next to large serif numerals.
/// Shrinks to fit instead of wrapping, so large system fonts never break it.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.amountMinor,
    required this.currencyCode,
    this.style,
    this.codeStyle,
  });

  /// Amount in minor units (for example paisa or cents).
  final int amountMinor;
  final String currencyCode;
  final TextStyle? style;
  final TextStyle? codeStyle;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = Money.format(amountMinor, currencyCode, locale);
    final numberStyle = style ?? context.textStyles.amount;
    final small =
        codeStyle ??
        context.textStyles.eyebrow.copyWith(color: numberStyle.color);

    return Semantics(
      label: '$number $currencyCode',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: numberStyle.fontSize! * 0.14),
              child: Text(currencyCode, style: small),
            ),
            const SizedBox(width: AppSpace.sm - 2),
            Text(number, style: numberStyle, textDirection: TextDirection.ltr),
          ],
        ),
      ),
    );
  }
}
