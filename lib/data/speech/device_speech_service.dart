import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_service.dart';

/// [SpeechService] backed by the Android recognizer via `speech_to_text`.
///
/// The plugin is a singleton whose listeners can only be set once, in
/// `initialize`, so this class routes events to the current session.
class DeviceSpeechService implements SpeechService {
  DeviceSpeechService() : _speech = SpeechToText();

  final SpeechToText _speech;
  bool _ready = false;

  void Function(String, bool)? _onWords;
  void Function(SpeechFailure?)? _onDone;
  SpeechFailure? _failure;
  bool _heardWords = false;

  @override
  Future<SpeechReadiness> initialize() async {
    if (_ready) return SpeechReadiness.ready;
    _ready = await _speech.initialize(
      onError: _handleError,
      onStatus: _handleStatus,
      // Bluetooth headsets are not needed and would need another permission.
      options: [SpeechToText.androidNoBluetooth],
    );
    if (_ready) return SpeechReadiness.ready;
    return await _speech.hasPermission
        ? SpeechReadiness.unavailable
        : SpeechReadiness.noPermission;
  }

  @override
  Future<List<SpeechLocale>> locales() async {
    if (!_ready) return const [];
    final names = await _speech.locales();
    return [for (final l in names) SpeechLocale(l.localeId, l.name)];
  }

  @override
  Future<void> listen({
    String? localeId,
    required void Function(String words, bool isFinal) onWords,
    required void Function(SpeechFailure? failure) onDone,
    void Function(double level)? onSoundLevel,
  }) async {
    _onWords = onWords;
    _onDone = onDone;
    _failure = null;
    _heardWords = false;
    try {
      await _speech.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) _heardWords = true;
          _onWords?.call(result.recognizedWords, result.finalResult);
        },
        onSoundLevelChange: onSoundLevel,
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
          pauseFor: const Duration(seconds: 4),
          listenFor: const Duration(seconds: 45),
        ),
      );
    } on ListenFailedException {
      _finish(SpeechFailure.other);
    }
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() async {
    _onWords = null;
    _onDone = null;
    await _speech.cancel();
  }

  void _handleError(SpeechRecognitionError error) {
    _failure = switch (error.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => SpeechFailure.noMatch,
      'error_network' ||
      'error_network_timeout' ||
      'error_server' ||
      'error_server_disconnected' => SpeechFailure.network,
      'error_busy' || 'error_too_many_requests' => SpeechFailure.busy,
      'error_language_not_supported' ||
      'error_language_unavailable' => SpeechFailure.language,
      _ => SpeechFailure.other,
    };
    // Keep what was already heard, even if the connection dropped later.
    if (error.permanent) _finish(_heardWords ? null : _failure);
  }

  void _handleStatus(String status) {
    if (status == SpeechToText.doneStatus) {
      _finish(_heardWords ? null : (_failure ?? SpeechFailure.noMatch));
    }
  }

  void _finish(SpeechFailure? failure) {
    final done = _onDone;
    _onDone = null;
    _onWords = null;
    done?.call(failure);
  }
}
