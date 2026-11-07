import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'app_tokens.dart';

/// Width rules so every screen reads well on small phones, foldables,
/// tablets and computers (Chromebooks, Android desktop windows).
/// Widths are logical pixels, following Material 3 window size classes.
abstract final class AppLayout {
  /// From here the window is wider than a phone held upright.
  static const medium = 600.0;

  /// From here there is room for two panes side by side.
  static const expanded = 840.0;

  /// Widest single column of cards and text; wider lines are hard to read.
  static const column = 640.0;

  /// Widest two-pane layout (the home screen on big screens).
  static const twoPane = 1200.0;

  /// Width the content can use, after notches and side system bars.
  /// Call with a context above the screen's [SafeArea].
  static double usableWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final insets = MediaQuery.paddingOf(context);
    return width - insets.left - insets.right;
  }

  static bool isExpanded(BuildContext context) =>
      usableWidth(context) >= expanded;

  /// Side margin that keeps content in a centred column of at most
  /// [maxWidth], and never less than the normal screen margin.
  static double gutter(BuildContext context, {double maxWidth = column}) {
    final width = usableWidth(context);
    final minimum = width >= medium ? AppSpace.xxl : AppSpace.screen;
    return math.max(minimum, (width - maxWidth) / 2);
  }

  /// Padding for a screen's scroll view or footer: centred column, with the
  /// given space above and below.
  static EdgeInsets page(
    BuildContext context, {
    double top = 0,
    double bottom = 0,
    double maxWidth = column,
  }) {
    final side = gutter(context, maxWidth: maxWidth);
    return EdgeInsets.fromLTRB(side, top, side, bottom);
  }
}
