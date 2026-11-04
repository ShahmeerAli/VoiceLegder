import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'round_icon_button.dart';

/// Header for inner screens: a large back button and the screen title.
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, required this.title, this.trailing});

  final String title;

  /// Optional action at the end, for example an edit button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton(
          icon: directional(
            context,
            RemixIcons.arrow_left_line,
            RemixIcons.arrow_right_line,
          ),
          tooltip: AppLocalizations.of(context).back,
          // maybePop respects PopScope, e.g. "Leave without saving?".
          onPressed: () => context.canPop()
              ? Navigator.of(context).maybePop()
              : context.go('/'),
        ),
        const SizedBox(width: AppSpace.lg),
        Expanded(child: Text(title, style: context.text.headlineSmall)),
        if (trailing != null) ...[
          const SizedBox(width: AppSpace.md),
          trailing!,
        ],
      ],
    );
  }
}
