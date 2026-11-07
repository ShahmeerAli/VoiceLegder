// Draws the launcher icons, splash logo and Play Store icon from
// [LogoPainter], so they always match the in-app logo.
//
// Run after changing the logo:  flutter test tool/generate_icons_test.dart
// It lives outside test/ so the normal `flutter test` does not rewrite files.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voiceledger/app/theme/app_colors.dart';
import 'package:voiceledger/app/widgets/app_logo.dart';

const _res = 'android/app/src/main/res';
const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

const _ink = AppPalette.paper;
const _rule = AppPalette.champagne;
const _tile = AppPalette.emerald;

Future<void> _write(String path, int px, LogoPainter painter) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('generate icons', (tester) async {
    await tester.runAsync(() async {
      for (final MapEntry(key: name, value: scale) in _densities.entries) {
        final dir = '$_res/mipmap-$name';
        // Android 7 (API 24-25): a ready-made rounded tile, 48 dp.
        await _write(
          '$dir/ic_launcher.png',
          (48 * scale).round(),
          const LogoPainter(ink: _ink, rule: _rule, tile: _tile),
        );
        // Android 8+: adaptive icon layers, 108 dp; the phone picks the shape.
        await _write(
          '$dir/ic_launcher_foreground.png',
          (108 * scale).round(),
          const LogoPainter(ink: _ink, rule: _rule, fullBleed: true),
        );
        // Android 13+ themed icons: one colour, the phone tints it.
        await _write(
          '$dir/ic_launcher_monochrome.png',
          (108 * scale).round(),
          const LogoPainter(
            ink: AppPalette.paper,
            rule: AppPalette.paper,
            fullBleed: true,
          ),
        );
        // Splash on Android 7-11 (Android 12+ uses the launcher icon).
        await _write(
          '$_res/drawable-$name/splash_logo.png',
          (96 * scale).round(),
          const LogoPainter(ink: _ink, rule: _rule, tile: _tile),
        );
      }
      // Play Console wants a 512 px square; it rounds the corners itself.
      await _write(
        'docs/store/icon-512.png',
        512,
        const LogoPainter(ink: _ink, rule: _rule, tile: _tile, tileRadius: 0),
      );
    });
  });
}
