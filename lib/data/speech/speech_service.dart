/// A language the phone's speech recognizer can listen in.
class SpeechLocale {
  const SpeechLocale(this.id, this.name);

  /// Recognizer id, for example "ur_PK" or "en-US".
  final String id;

  /// Display name from the phone, in the phone's language.
  final String name;

  /// Normalized "ur-PK" form, for comparing ids from different sources.
  String get tag => id.replaceAll('_', '-');

  String get languageCode => tag.split('-').first.toLowerCase();
}

enum SpeechReadiness { ready, noPermission, unavailable }

/// Why listening ended without words.
enum SpeechFailure { noMatch, network, busy, language, other }

/// Wraps the phone's speech recognizer so screens and tests do not depend
/// on the plugin.
abstract interface class SpeechService {
  /// Asks for the microphone permission the first time. Safe to call again.
  Future<SpeechReadiness> initialize();

  /// Languages the recognizer reports. May be empty on some phones.
  Future<List<SpeechLocale>> locales();

  /// Starts listening. [onWords] gets the transcript so far; [onDone] is
  /// called once when listening ends, with a failure if it did not work.
  Future<void> listen({
    String? localeId,
    required void Function(String words, bool isFinal) onWords,
    required void Function(SpeechFailure? failure) onDone,
    void Function(double level)? onSoundLevel,
  });

  /// Stops and keeps what was heard.
  Future<void> stop();

  /// Stops and throws away what was heard.
  Future<void> cancel();
}

/// Picks the recognizer language: the owner's choice if the phone still
/// supports it, else the best match for the app language and the phone's
/// country, else null (the phone's default).
String? pickSpeechLocale({
  required List<SpeechLocale> available,
  required String? saved,
  required String languageCode,
  required String? countryCode,
}) {
  if (saved != null) {
    final savedTag = saved.replaceAll('_', '-');
    if (available.isEmpty || available.any((l) => l.tag == savedTag)) {
      return saved;
    }
  }
  if (available.isEmpty) return null;
  if (countryCode != null) {
    final exact = '$languageCode-$countryCode'.toLowerCase();
    for (final locale in available) {
      if (locale.tag.toLowerCase() == exact) return locale.id;
    }
  }
  for (final locale in available) {
    if (locale.languageCode == languageCode) return locale.id;
  }
  return null;
}
