import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// Small pill label placed above headings, e.g. the date.
class EyebrowTag extends StatelessWidget {
  const EyebrowTag({
    super.key,
    required this.text,
    this.color,
    this.background,
    this.showDot = true,
  });

  final String text;
  final Color? color;
  final Color? background;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = color ?? colors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.xs + 2,
      ),
      decoration: ShapeDecoration(
        color: background ?? colors.shell,
        shape: StadiumBorder(side: BorderSide(color: colors.hairline)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
          ],
          Flexible(
            child: Text(
              text.toUpperCase(),
              style: context.textStyles.eyebrow.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
