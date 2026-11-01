import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// A card built like machined hardware: an inner face sitting in an outer
/// tray, with concentric corners and a soft, wide shadow.
class BezelCard extends StatelessWidget {
  const BezelCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.xl),
    this.coreColor,
    this.highlightColor,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Inner face colour. Defaults to [AppColors.surface].
  final Color? coreColor;

  /// Bevel line on the inner face. Defaults to [AppColors.surfaceHighlight].
  final Color? highlightColor;

  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppRadius.bezelGap),
      decoration: BoxDecoration(
        color: colors.shell,
        borderRadius: AppRadius.bezelOuterAll,
        border: Border.all(color: colors.hairline),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.07),
                  blurRadius: 40,
                  spreadRadius: -12,
                  offset: const Offset(0, 18),
                ),
              ]
            : null,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: coreColor ?? colors.surface,
          borderRadius: AppRadius.bezelInnerAll,
          border: Border.all(color: highlightColor ?? colors.surfaceHighlight),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
