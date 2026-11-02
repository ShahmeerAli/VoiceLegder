import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// Renders the small Markdown subset used by the legal pages:
/// `## ` headings, `- ` bullets, paragraphs and `**bold**`. The `# ` title
/// is skipped because the screen header already shows it.
class LegalMarkdown extends StatelessWidget {
  const LegalMarkdown({super.key, required this.markdown});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    final paragraph = <String>[];
    final body = context.text.bodyLarge?.copyWith(
      height: 1.6,
      color: context.colors.textSecondary,
    );

    void flush() {
      if (paragraph.isEmpty) return;
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.lg),
          child: Text.rich(_inline(paragraph.join(' '), body)),
        ),
      );
      paragraph.clear();
    }

    for (final raw in markdown.split('\n')) {
      final line = raw.trimRight();
      if (line.startsWith('# ')) {
        flush();
      } else if (line.startsWith('## ')) {
        flush();
        children.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpace.xl,
              bottom: AppSpace.md,
            ),
            child: Text(line.substring(3), style: context.text.titleLarge),
          ),
        );
      } else if (line.startsWith('- ')) {
        flush();
        children.add(_Bullet(span: _inline(line.substring(2), body)));
      } else if (line.isEmpty) {
        flush();
      } else {
        paragraph.add(line);
      }
    }
    flush();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  static TextSpan _inline(String text, TextStyle? style) {
    final parts = text.split('**');
    return TextSpan(
      style: style,
      children: [
        for (var i = 0; i < parts.length; i++)
          TextSpan(
            text: parts[i],
            style: i.isOdd
                ? const TextStyle(fontWeight: FontWeight.w600)
                : null,
          ),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.span});

  final TextSpan span;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.xs,
        bottom: AppSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 11),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(child: Text.rich(span)),
        ],
      ),
    );
  }
}
