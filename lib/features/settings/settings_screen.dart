import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../core/config/app_info.dart';
import '../../l10n/app_localizations.dart';
import '../legal/legal_document.dart';
import 'export_ledger.dart';
import 'pickers.dart';
import 'settings_controller.dart';
import 'widgets/settings_group.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final version = ref.watch(packageInfoProvider).value;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppLayout.page(
            context,
            top: AppSpace.lg,
            bottom: AppSpace.xxxl,
          ),
          children: [
            AppTopBar(title: l10n.settingsTitle),
            const SizedBox(height: AppSpace.xxl),
            SettingsGroup(
              label: l10n.sectionShop,
              rows: [
                SettingsRow(
                  icon: RemixIcons.translate_2,
                  title: l10n.language,
                  value: languageLabel(l10n, settings.languageCode),
                  onTap: () => pickLanguage(context, ref),
                ),
                SettingsRow(
                  icon: RemixIcons.mic_line,
                  title: l10n.speechLanguage,
                  value: speechLabel(l10n, settings.speechLocale),
                  onTap: () => pickSpeechLanguage(context, ref),
                ),
                SettingsRow(
                  icon: RemixIcons.coins_line,
                  title: l10n.currency,
                  value: currencyLabel(settings.currencyCode),
                  onTap: () => pickCurrency(context, ref),
                ),
                SettingsRow(
                  icon: RemixIcons.contrast_2_line,
                  title: l10n.appearance,
                  value: themeLabel(l10n, settings.themeMode),
                  onTap: () => pickThemeMode(context, ref),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsGroup(
              label: l10n.sectionData,
              rows: [
                SettingsRow(
                  icon: RemixIcons.file_download_line,
                  title: l10n.exportEntries,
                  value: 'CSV',
                  onTap: () => exportLedger(context, ref),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsGroup(
              label: l10n.sectionLegal,
              rows: [
                for (final doc in LegalDocument.values)
                  SettingsRow(
                    icon: doc == LegalDocument.privacy
                        ? RemixIcons.shield_check_line
                        : RemixIcons.file_text_line,
                    title: doc.title(l10n),
                    onTap: () => context.push(AppRoutes.legal(doc)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            SettingsGroup(
              label: l10n.sectionAbout,
              rows: [
                SettingsRow(
                  icon: RemixIcons.information_line,
                  title: l10n.version,
                  value: version == null
                      ? null
                      : '${version.version} (${version.buildNumber})',
                ),
                if (AppInfo.supportEmail.isNotEmpty)
                  SettingsRow(
                    icon: RemixIcons.mail_line,
                    title: l10n.contactSupport,
                    value: AppInfo.supportEmail,
                    onTap: () => launchUrl(
                      Uri(
                        scheme: 'mailto',
                        path: AppInfo.supportEmail,
                        queryParameters: {'subject': AppInfo.appName},
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            const Center(child: AppLogo(size: 48)),
            const SizedBox(height: AppSpace.sm),
            Text(
              AppInfo.appName,
              textAlign: TextAlign.center,
              style: context.text.titleMedium,
            ),
            const SizedBox(height: AppSpace.md),
            _PrivacyNote(text: l10n.recordsStayOnPhone),
          ],
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(RemixIcons.lock_line, size: 16, color: colors.textSecondary),
        const SizedBox(width: AppSpace.sm),
        Flexible(child: Text(text, style: context.text.bodySmall)),
      ],
    );
  }
}
