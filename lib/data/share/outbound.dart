import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands text, links and files to other apps (WhatsApp, the share sheet).
/// Behind an interface so tests never call the platform.
abstract interface class Outbound {
  /// Opens [uri] in another app. Returns false if nothing could open it.
  Future<bool> openExternal(Uri uri);

  /// Opens the phone's share sheet with [text].
  Future<void> shareText(String text);

  /// Opens the share sheet with one file.
  Future<void> shareFile(String path, {required String mimeType, String? name});
}

class DeviceOutbound implements Outbound {
  const DeviceOutbound();

  @override
  Future<bool> openExternal(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  @override
  Future<void> shareFile(
    String path, {
    required String mimeType,
    String? name,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: mimeType, name: name)],
    ),
  );
}
