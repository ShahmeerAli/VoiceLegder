import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';

/// The words heard so far, in large type. Shows [placeholder] until the
/// first word arrives.
class LiveTranscript extends StatelessWidget {
  const LiveTranscript({
    super.key,
    required this.words,
    required this.placeholder,
    this.isProblem = false,
  });

  final String words;
  final String placeholder;
  final bool isProblem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final empty = words.isEmpty;
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: colors.shell,
        borderRadius: AppRadius.tileAll,
        border: Border.all(color: colors.hairline),
      ),
      child: Semantics(
        liveRegion: true,
        child: Text(
          empty ? placeholder : words,
          style: empty
              ? context.text.bodyLarge?.copyWith(
                  color: isProblem ? colors.textPrimary : colors.textSecondary,
                )
              : context.text.headlineSmall,
        ),
      ),
    );
  }
}

/// Large mic that gently swells with the voice level while listening.
/// Tapping it stops listening (or starts again after a problem).
class ListeningMic extends StatelessWidget {
  const ListeningMic({
    super.key,
    required this.active,
    required this.level,
    required this.semanticLabel,
    required this.onPressed,
  });

  final bool active;

  /// Recognizer sound level. On Android roughly -2 (quiet) to 10 (loud).
  final double level;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    final swell = active && !still
        ? 1 + ((level + 2) / 12).clamp(0.0, 1.0) * 0.14
        : 1.0;

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSize.mic * 1.5,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft halo behind the button; scale only, no blur.
            AnimatedScale(
              scale: swell,
              duration: AppMotion.press,
              curve: AppMotion.ease,
              child: Container(
                width: AppSize.mic * 1.3,
                height: AppSize.mic * 1.3,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.brand.withValues(alpha: active ? 0.12 : 0.05),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
            Material(
              color: active ? colors.brand : colors.shell,
              shape: CircleBorder(side: BorderSide(color: colors.hairline)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: AppSize.mic,
                  child: Icon(
                    active ? RemixIcons.stop_fill : RemixIcons.mic_fill,
                    size: AppSize.mic * 0.38,
                    color: active ? colors.onBrand : colors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
