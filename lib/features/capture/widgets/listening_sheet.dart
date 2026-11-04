import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/widgets.dart';
import '../../../data/speech/speech_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/settings_controller.dart';
import 'listening_parts.dart';

/// What the listening sheet ended with.
class ListenOutcome {
  const ListenOutcome.heard(this.transcript, this.localeTag)
    : typeInstead = false;
  const ListenOutcome.typeInstead()
    : transcript = null,
      localeTag = null,
      typeInstead = true;

  final String? transcript;

  /// Recognizer language used, e.g. "ur-PK"; null for the phone default.
  final String? localeTag;
  final bool typeInstead;
}

/// Listens and shows the words live. Closes by itself when the owner stops
/// talking. Returns null if cancelled.
Future<ListenOutcome?> showListeningSheet(BuildContext context) =>
    showAppSheet<ListenOutcome>(
      context,
      isDismissible: false,
      builder: (context) => const _ListeningSheet(),
    );

enum _Phase { starting, listening, failed }

class _ListeningSheet extends ConsumerStatefulWidget {
  const _ListeningSheet();

  @override
  ConsumerState<_ListeningSheet> createState() => _ListeningSheetState();
}

class _ListeningSheetState extends ConsumerState<_ListeningSheet> {
  late final SpeechService _speech = ref.read(speechServiceProvider);
  _Phase _phase = _Phase.starting;
  String _words = '';
  double _level = 0;
  String? _problem;
  String? _localeId;
  String? _localeName;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    if (!_closed) _speech.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _phase = _Phase.starting;
      _words = '';
      _problem = null;
    });
    final readiness = await _speech.initialize();
    if (!mounted) return;
    if (readiness != SpeechReadiness.ready) {
      return _fail(
        readiness == SpeechReadiness.noPermission
            ? l10n.micPermissionOff
            : l10n.speechUnavailable,
      );
    }
    if (_localeId == null) await _chooseLocale();
    if (!mounted) return;
    setState(() => _phase = _Phase.listening);
    await _speech.listen(
      localeId: _localeId,
      onWords: (words, _) {
        if (mounted) setState(() => _words = words);
      },
      onSoundLevel: (level) {
        if (mounted) setState(() => _level = level);
      },
      onDone: _onDone,
    );
  }

  Future<void> _chooseLocale() async {
    final available = await _speech.locales();
    if (!mounted) return;
    final id = pickSpeechLocale(
      available: available,
      saved: ref.read(settingsProvider).speechLocale,
      languageCode: Localizations.localeOf(context).languageCode,
      countryCode:
          WidgetsBinding.instance.platformDispatcher.locale.countryCode,
    );
    _localeId = id;
    _localeName = available.where((l) => l.id == id).firstOrNull?.name;
  }

  void _onDone(SpeechFailure? failure) {
    if (!mounted || _closed) return;
    final l10n = AppLocalizations.of(context);
    final words = _words.trim();
    if (failure == null && words.isNotEmpty) {
      _closed = true;
      Navigator.of(
        context,
      ).pop(ListenOutcome.heard(words, _localeId?.replaceAll('_', '-')));
      return;
    }
    _fail(switch (failure) {
      SpeechFailure.network => l10n.speechNeedsInternet,
      SpeechFailure.language => l10n.speechLanguageMissing,
      SpeechFailure.busy || SpeechFailure.other => l10n.speechBusy,
      SpeechFailure.noMatch || null => l10n.speechNoMatch,
    });
  }

  void _fail(String message) {
    setState(() {
      _phase = _Phase.failed;
      _problem = message;
      _level = 0;
    });
  }

  void _close([ListenOutcome? outcome]) {
    _closed = true;
    _speech.cancel();
    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listening = _phase == _Phase.listening;
    final failed = _phase == _Phase.failed;

    return SheetBody(
      title: failed ? l10n.speechProblemTitle : l10n.listening,
      subtitle: listening ? _localeName : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LiveTranscript(
            words: _words,
            placeholder: failed ? _problem! : l10n.exampleHint,
            isProblem: failed,
          ),
          const SizedBox(height: AppSpace.xl),
          Center(
            child: ListeningMic(
              active: listening,
              level: _level,
              semanticLabel: listening ? l10n.stopListening : l10n.tryAgain,
              onPressed: listening ? _speech.stop : (failed ? _start : null),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          if (failed)
            PillButton(
              label: l10n.tryAgain,
              icon: RemixIcons.refresh_line,
              onPressed: _start,
              expand: true,
            )
          else
            PillButton(
              label: l10n.done,
              icon: RemixIcons.check_line,
              onPressed: listening ? _speech.stop : null,
              expand: true,
            ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: l10n.typeInstead,
                  icon: RemixIcons.keyboard_line,
                  variant: PillVariant.quiet,
                  onPressed: () => _close(const ListenOutcome.typeInstead()),
                  compact: true,
                  expand: true,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: PillButton(
                  label: l10n.cancel,
                  icon: RemixIcons.close_line,
                  variant: PillVariant.quiet,
                  onPressed: _close,
                  compact: true,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
