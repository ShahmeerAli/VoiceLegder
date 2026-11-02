import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';

import '../theme/app_theme.dart';
import 'press_scale.dart';

/// The main action of the app: a large round mic set inside a brass ring.
class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
    this.size = AppSize.mic,
  });

  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.94,
        builder: (context, _) => Container(
          padding: const EdgeInsets.all(AppSpace.xs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.accent.withValues(alpha: 0.6),
              width: 1.5,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colors.brand.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: colors.brand,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed == null
                    ? null
                    : () {
                        // A firm tap the owner can feel in a noisy shop.
                        HapticFeedback.mediumImpact();
                        onPressed!();
                      },
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(
                    RemixIcons.mic_fill,
                    size: size * 0.4,
                    color: colors.onBrand,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
