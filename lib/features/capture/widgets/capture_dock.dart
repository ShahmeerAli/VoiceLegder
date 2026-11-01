import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// Floating island at the bottom of the home screen: speak or type.
/// The mic sits on the thumb side (end), which flips for right-to-left.
class CaptureDock extends StatelessWidget {
  const CaptureDock({super.key, required this.onSpeak, required this.onType});

  final VoidCallback? onSpeak;
  final VoidCallback? onType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BezelCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.md,
        AppSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.tapToSpeak, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  l10n.speakHint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: AppSpace.md),
                PillButton(
                  label: l10n.typeInstead,
                  icon: RemixIcons.keyboard_line,
                  onPressed: onType,
                  variant: PillVariant.quiet,
                  compact: true,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Padding(
            padding: const EdgeInsets.all(AppSpace.xs),
            child: MicButton(
              onPressed: onSpeak,
              semanticLabel: l10n.tapToSpeak,
            ),
          ),
        ],
      ),
    );
  }
}
