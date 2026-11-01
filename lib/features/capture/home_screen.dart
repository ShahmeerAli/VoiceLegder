import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Main screen: today's total, the mic button, and the latest entries.
/// Placeholder until the capture flow is built in week 1.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(l10n.todayTotal, style: theme.textTheme.titleMedium),
              Text('0', style: theme.textTheme.displayMedium),
              const Spacer(),
              Text(l10n.noEntriesYet, textAlign: TextAlign.center),
              const Spacer(),
              SizedBox.square(
                dimension: 96,
                child: FilledButton(
                  onPressed: null,
                  style: FilledButton.styleFrom(shape: const CircleBorder()),
                  child: const Icon(Icons.mic, size: 48),
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.tapToSpeak, style: theme.textTheme.titleMedium),
              TextButton(onPressed: null, child: Text(l10n.typeInstead)),
            ],
          ),
        ),
      ),
    );
  }
}
