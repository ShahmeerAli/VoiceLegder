import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// Shrinks its child slightly while a finger is down, like a physical key.
/// Taps are still handled by the child (for example an [InkWell]).
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.builder, this.scale = 0.97});

  /// Builds the child. `pressed` lets inner parts react too.
  final Widget Function(BuildContext context, bool pressed) builder;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: AppMotion.press,
        curve: AppMotion.ease,
        child: widget.builder(context, _pressed),
      ),
    );
  }
}
