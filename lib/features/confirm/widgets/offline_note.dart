import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';

/// A calm note that the app could not reach the internet.
class OfflineNote extends StatelessWidget {
  const OfflineNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: colors.owed.withValues(alpha: 0.08),
        borderRadius: AppRadius.tileAll,
        border: Border.all(color: colors.owed.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(RemixIcons.wifi_off_line, size: 20, color: colors.owed),
          const SizedBox(width: AppSpace.md),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}
