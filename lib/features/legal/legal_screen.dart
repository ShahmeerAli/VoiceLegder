import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'legal_document.dart';
import 'legal_markdown.dart';

/// Shows the privacy policy or the terms of service.
class LegalScreen extends ConsumerWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = ref.watch(legalTextProvider((document, lang)));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.lg,
            AppSpace.screen,
            AppSpace.xxxl,
          ),
          children: [
            AppTopBar(title: document.title(l10n)),
            const SizedBox(height: AppSpace.xl),
            ...text.when(
              loading: () => [
                const Padding(
                  padding: EdgeInsets.all(AppSpace.xxxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (_, _) => [
                Text(l10n.loadFailed, style: context.text.bodyLarge),
              ],
              data: (legal) => [
                if (legal.languageCode != lang) ...[
                  _Notice(text: l10n.legalEnglishOnly),
                  const SizedBox(height: AppSpace.xl),
                ],
                _InLanguage(
                  languageCode: legal.languageCode,
                  child: LegalMarkdown(markdown: legal.markdown),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Lays the document out in its own language and script, even when the app
/// is showing another one (English text inside the Urdu app).
class _InLanguage extends StatelessWidget {
  const _InLanguage({required this.languageCode, required this.child});

  final String languageCode;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final locale = Locale(languageCode);
    if (locale == Localizations.localeOf(context)) return child;
    return Directionality(
      textDirection: languageCode == 'ur'
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Theme(
        data: AppTheme.build(
          brightness: Theme.of(context).brightness,
          locale: locale,
        ),
        child: child,
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: colors.shell,
        borderRadius: AppRadius.tileAll,
        border: Border.all(color: colors.hairline),
      ),
      child: Row(
        children: [
          Icon(RemixIcons.translate_2, color: colors.accent),
          const SizedBox(width: AppSpace.md),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}
