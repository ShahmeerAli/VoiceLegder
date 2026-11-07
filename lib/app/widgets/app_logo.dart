import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The app's mark: a microphone whose grille lines are ledger rules,
/// standing on the double rule a bookkeeper draws under a total.
///
/// Drawn in code so the in-app logo and the launcher icons
/// (`tool/generate_icons_test.dart`) always match.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: LogoPainter(
          ink: colors.onHero,
          rule: colors.accent,
          tile: colors.heroSurface,
        ),
      ),
    );
  }
}

/// Paints the mark on the 108-unit grid of an Android adaptive icon, whose
/// visible part is the middle 72 units.
class LogoPainter extends CustomPainter {
  const LogoPainter({
    required this.ink,
    required this.rule,
    this.tile,
    this.tileRadius = 0.24,
    this.fullBleed = false,
  });

  /// Microphone colour.
  final Color ink;

  /// Colour of the double rule under the microphone.
  final Color rule;

  /// Background tile; null paints the mark alone on transparent.
  final Color? tile;

  /// Corner radius of the tile, as a fraction of its side.
  final double tileRadius;

  /// True draws the whole 108-unit grid (adaptive icon layers). False fits
  /// the visible 72 units to [size] (in-app logo, legacy icons).
  final bool fullBleed;

  static const grid = 108.0;
  static const visible = 72.0;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final offset = Offset((size.width - side) / 2, (size.height - side) / 2);
    if (tile != null) {
      final rect = offset & Size.square(side);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(side * tileRadius)),
        Paint()..color = tile!,
      );
    }
    final scale = side / (fullBleed ? grid : visible);
    canvas
      ..save()
      ..translate(offset.dx + side / 2, offset.dy + side / 2)
      ..scale(scale)
      ..translate(-grid / 2, -grid / 2);
    _paintMark(canvas);
    canvas.restore();
  }

  void _paintMark(Canvas canvas) {
    // Capsule with two ledger lines cut through it.
    final capsule = Path()
      ..addRRect(RRect.fromLTRBR(45, 29, 63, 56, const Radius.circular(9)));
    final lines = Path()
      ..addRect(const Rect.fromLTRB(40, 38.5, 68, 41))
      ..addRect(const Rect.fromLTRB(40, 45, 68, 47.5));
    canvas.drawPath(
      Path.combine(PathOperation.difference, capsule, lines),
      Paint()..color = ink,
    );

    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    // Holder: a cradle under the capsule, then the stem.
    canvas
      ..drawArc(
        Rect.fromCircle(center: const Offset(54, 45), radius: 14),
        0.12,
        math.pi - 0.24,
        false,
        stroke,
      )
      ..drawLine(const Offset(54, 59), const Offset(54, 66), stroke);

    // The double rule under a total.
    final rulePaint = Paint()
      ..color = rule
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(42, 71.5), const Offset(66, 71.5), rulePaint)
      ..drawLine(const Offset(42, 76.5), const Offset(66, 76.5), rulePaint);
  }

  @override
  bool shouldRepaint(LogoPainter old) =>
      old.ink != ink ||
      old.rule != rule ||
      old.tile != tile ||
      old.tileRadius != tileRadius ||
      old.fullBleed != fullBleed;
}
