/// Configuration for the online parser proxy.
///
/// In a real deployment, these could come from a remote config service or
/// compile-time `--dart-define` flags. For now they live here so every
/// file that needs them imports one place.
abstract final class ProxyConfig {
  /// The full URL of the Cloudflare Worker.
  ///
  /// Override at build time with:
  /// ```
  /// flutter run --dart-define=PROXY_URL=https://voiceledger-proxy.xxx.workers.dev
  /// ```
  static const proxyUrl = String.fromEnvironment(
    'PROXY_URL',
    defaultValue: '', // empty → online parser is disabled, local-only
  );

  /// Optional shared secret the worker checks. Set via:
  /// ```
  /// flutter run --dart-define=APP_SECRET=your-secret-here
  /// ```
  static const appSecret = String.fromEnvironment(
    'APP_SECRET',
    defaultValue: '',
  );

  /// Whether the online parser is configured.
  static bool get isEnabled => proxyUrl.isNotEmpty;
}
