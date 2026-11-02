import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'press_scale.dart';

enum PillVariant { primary, quiet }

/// Rounded pill button. The trailing icon sits in its own circle and
/// nudges forward while pressed.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = PillVariant.primary,
    this.compact = false,
    this.expand = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final PillVariant variant;

  /// Smaller height for secondary actions inside cards. Still >= 48 dp.
  final bool compact;

  /// Fill the available width, label at the start and icon at the end.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = variant == PillVariant.primary;
    final background = primary ? colors.brand : colors.surface;
    final foreground = primary ? colors.onBrand : colors.textPrimary;
    final circle = primary
        ? colors.onBrand.withValues(alpha: 0.14)
        : colors.shell;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final height = compact ? AppSize.minTouch : AppSize.button;
    final circleSize = compact ? 34.0 : AppSize.iconCircle;

    final button = PressScale(
      builder: (context, pressed) => Material(
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: primary ? BorderSide.none : BorderSide(color: colors.hairline),
        ),
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: compact ? AppSpace.lg : 22,
                end: (height - circleSize) / 2,
                top: AppSpace.xs,
                bottom: AppSpace.xs,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  Flexible(
                    fit: expand ? FlexFit.tight : FlexFit.loose,
                    child: Text(
                      label,
                      style: context.text.labelLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  AnimatedSlide(
                    offset: pressed
                        ? Offset(rtl ? -0.08 : 0.08, -0.04)
                        : Offset.zero,
                    duration: AppMotion.press,
                    curve: AppMotion.ease,
                    child: Container(
                      width: circleSize,
                      height: circleSize,
                      decoration: BoxDecoration(
                        color: circle,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 18, color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Disabled buttons fade so it is clear they cannot be tapped yet.
    return onPressed == null ? Opacity(opacity: 0.4, child: button) : button;
  }
}
