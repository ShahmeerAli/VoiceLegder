import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Spacing scale. Layouts breathe: prefer the larger steps between sections.
abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// Side margin of every screen.
  static const screen = 20.0;
}

/// Corner radii. Inner radius = outer radius - shell gap, so the curves of
/// nested surfaces stay concentric.
abstract final class AppRadius {
  static const bezelOuter = 32.0;
  static const bezelGap = 6.0;
  static const bezelInner = bezelOuter - bezelGap;

  static const tile = 20.0;

  static const bezelOuterAll = BorderRadius.all(Radius.circular(bezelOuter));
  static const bezelInnerAll = BorderRadius.all(Radius.circular(bezelInner));
  static const tileAll = BorderRadius.all(Radius.circular(tile));
}

/// Touch targets. Shopkeepers use the app one-handed, often in a hurry.
abstract final class AppSize {
  static const minTouch = 48.0;
  static const button = 56.0;
  static const mic = 76.0;
  static const iconCircle = 40.0;
}

/// Motion. Animate transform and opacity only; keep it light for 2 GB phones.
abstract final class AppMotion {
  /// Fast start with a long, soft settle, so movement feels like real mass.
  static const ease = Cubic(0.32, 0.72, 0, 1);

  static const press = Duration(milliseconds: 160);
  static const short = Duration(milliseconds: 280);
  static const reveal = Duration(milliseconds: 900);

  /// Delay between items in a staggered entrance, as a fraction of [reveal].
  static const stagger = 0.08;
}
