import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../domain/ledger_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Things said offline: "Waiting for internet" or "Ready to check".
/// Tap to open; swipe to remove (with Undo).
class PendingCard extends StatelessWidget {
  const PendingCard({
    super.key,
    required this.items,
    required this.onOpen,
    required this.onDelete,
  });

  final List<PendingParse> items;
  final void Function(PendingParse) onOpen;
  final void Function(PendingParse) onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BezelCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadius.bezelInnerAll,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  indent: AppSpace.lg,
                  endIndent: AppSpace.lg,
                  color: colors.hairline,
                ),
              _PendingTile(
                item: items[i],
                onOpen: () => onOpen(items[i]),
                onDelete: () => onDelete(items[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({
    required this.item,
    required this.onOpen,
    required this.onDelete,
  });

  final PendingParse item;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final ready = item.isReady;
    final tint = ready ? colors.moneyIn : colors.owed;

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.delete): onDelete,
      },
      child: Dismissible(
        key: ValueKey('pending-${item.id}'),
        onDismissed: (_) => onDelete(),
        child: InkWell(
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.md,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: tint.withValues(alpha: 0.22)),
                    ),
                    child: Icon(
                      ready
                          ? RemixIcons.checkbox_circle_line
                          : RemixIcons.wifi_off_line,
                      size: 20,
                      color: tint,
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.transcript,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ready ? l10n.readyToCheck : l10n.waitingForInternet,
                          style: context.text.labelMedium?.copyWith(
                            color: tint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
