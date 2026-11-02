import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'press_scale.dart';

/// Circular icon button with a 48 dp touch target, used in screen headers.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: PressScale(
        scale: 0.92,
        builder: (context, _) => Material(
          color: colors.shell,
          shape: CircleBorder(side: BorderSide(color: colors.hairline)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: AppSize.minTouch,
              child: Icon(icon, size: 22, color: colors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Picks the icon that points "forward" or "back" in the current reading
/// direction, so arrows flip for Urdu and Arabic.
IconData directional(BuildContext context, IconData ltr, IconData rtl) =>
    Directionality.of(context) == TextDirection.rtl ? rtl : ltr;
