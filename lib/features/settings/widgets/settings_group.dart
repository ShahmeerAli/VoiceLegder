import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';

/// A labelled card holding a list of [SettingsRow]s.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.label, required this.rows});

  final String label;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpace.sm,
            bottom: AppSpace.md,
          ),
          child: Text(label.toUpperCase(), style: context.textStyles.eyebrow),
        ),
        BezelCard(
          elevated: false,
          padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 72,
                    endIndent: AppSpace.lg,
                    color: context.colors.hairline,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One tappable setting: icon, title, current value and a chevron.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.bezelInnerAll,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          child: Row(
            children: [
              Container(
                width: AppSize.iconCircle,
                height: AppSize.iconCircle,
                decoration: BoxDecoration(
                  color: colors.shell,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: colors.accent),
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                flex: 3,
                child: Text(title, style: context.text.titleMedium),
              ),
              if (value != null) ...[
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  flex: 2,
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: context.text.labelMedium,
                  ),
                ),
              ],
              if (onTap != null) ...[
                const SizedBox(width: AppSpace.xs),
                Icon(
                  directional(
                    context,
                    RemixIcons.arrow_right_s_line,
                    RemixIcons.arrow_left_s_line,
                  ),
                  size: 20,
                  color: colors.textTertiary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
