import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../app/router.dart';
import '../../app/theme/app_theme.dart';
import '../../app/widgets/widgets.dart';
import '../../core/currencies.dart';
import '../../core/languages.dart';
import '../../l10n/app_localizations.dart';
import '../legal/legal_document.dart';
import '../settings/pickers.dart';
import '../settings/settings_controller.dart';

/// First launch: choose language and currency, see what happens to data,
/// accept the terms. One screen, so the owner is recording within a minute.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final activeLanguage = Localizations.localeOf(context).languageCode;
    final currency = currencyByCode(ref.watch(currencyCodeProvider));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  AppSpace.xxl,
                  AppSpace.screen,
                  AppSpace.xl,
                ),
                children: [
                  // Language comes first, before any text the owner may
                  // not be able to read.
                  // Own line, scaled down if needed, so every language
                  // name fits even on small phones with large text.
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        label: l10n.language,
                        child: _LanguageSwitch(
                          active: activeLanguage,
                          onChanged: (code) => ref
                              .read(settingsProvider.notifier)
                              .setLanguage(code),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _BrandMark(),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: EyebrowTag(text: l10n.welcomeEyebrow),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Text(l10n.welcomeTitle, style: context.text.headlineLarge),
                  const SizedBox(height: AppSpace.md),
                  Text(
                    l10n.welcomeSubtitle,
                    style: context.text.bodyLarge?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  BezelCard(
                    elevated: false,
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Column(
                      children: [
                        _Feature(
                          icon: RemixIcons.mic_line,
                          text: l10n.welcomeFeatureSpeak,
                        ),
                        _Feature(
                          icon: RemixIcons.checkbox_circle_line,
                          text: l10n.welcomeFeatureConfirm,
                        ),
                        _Feature(
                          icon: RemixIcons.smartphone_line,
                          text: l10n.recordsStayOnPhone,
                        ),
                        _Feature(
                          icon: RemixIcons.shield_check_line,
                          text: l10n.welcomeDataNotice,
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.xxl),
                  _Label(text: l10n.currency),
                  _CurrencyTile(
                    currency: currency,
                    onTap: () => pickCurrency(context, ref),
                  ),
                ],
              ),
            ),
            // Hairline so scrolled text never looks like part of the footer.
            Divider(height: 1, color: colors.hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screen,
                AppSpace.md,
                AppSpace.screen,
                AppSpace.lg,
              ),
              child: Column(
                children: [
                  Text(
                    l10n.consentText,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall,
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (final doc in LegalDocument.values)
                        TextButton(
                          onPressed: () => context.push(AppRoutes.legal(doc)),
                          child: Text(
                            doc.title(l10n),
                            style: context.text.labelLarge?.copyWith(
                              color: colors.brand,
                              decoration: TextDecoration.underline,
                              decorationColor: colors.brand,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  PillButton(
                    label: l10n.getStarted,
                    icon: directional(
                      context,
                      RemixIcons.arrow_right_line,
                      RemixIcons.arrow_left_line,
                    ),
                    expand: true,
                    onPressed: () async {
                      await ref
                          .read(settingsProvider.notifier)
                          .completeOnboarding();
                      if (context.mounted) context.go(AppRoutes.home);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.xs),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.accent.withValues(alpha: 0.6)),
        ),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.brand,
            shape: BoxShape.circle,
          ),
          child: Icon(RemixIcons.mic_fill, color: colors.onBrand, size: 24),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text, this.last = false});

  final IconData icon;
  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: Text(text, style: context.text.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.sm,
        bottom: AppSpace.md,
      ),
      child: Text(text.toUpperCase(), style: context.textStyles.eyebrow),
    );
  }
}

/// Segmented control with each language written in its own script.
class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({required this.active, required this.onChanged});

  final String active;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: ShapeDecoration(
        color: colors.shell,
        shape: StadiumBorder(side: BorderSide(color: colors.hairline)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in languageNames.entries)
            _Segment(
              label: entry.value,
              // Each name in its own script's font, whatever the app shows.
              fontFamily: entry.key == 'ur' ? AppFonts.urdu : AppFonts.sans,
              selected: entry.key == active,
              onTap: () => onChanged(entry.key),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.fontFamily,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String fontFamily;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: AppMotion.short,
        curve: AppMotion.ease,
        decoration: ShapeDecoration(
          color: selected ? colors.brand : colors.shell.withValues(alpha: 0),
          shape: const StadiumBorder(),
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSize.minTouch,
                minWidth: 72,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: context.text.labelLarge?.copyWith(
                      fontFamily: fontFamily,
                      letterSpacing: 0,
                      height: 1.2,
                      color: selected ? colors.onBrand : colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  const _CurrencyTile({required this.currency, required this.onTap});

  final CurrencyOption currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.tileAll,
        side: BorderSide(color: colors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          child: Row(
            children: [
              Text(
                currency.symbol,
                style: context.textStyles.amount.copyWith(color: colors.accent),
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(currency.code, style: context.text.titleMedium),
                    Text(currency.name, style: context.text.bodySmall),
                  ],
                ),
              ),
              Icon(
                directional(
                  context,
                  RemixIcons.arrow_right_s_line,
                  RemixIcons.arrow_left_s_line,
                ),
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
