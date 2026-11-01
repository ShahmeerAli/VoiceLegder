import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// Fades and lifts its child into place, in turn with its siblings.
/// Drive several of these from one controller to keep the cost low.
class StaggeredReveal extends StatefulWidget {
  const StaggeredReveal({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
  });

  final Animation<double> animation;
  final int index;
  final Widget child;

  @override
  State<StaggeredReveal> createState() => _StaggeredRevealState();
}

class _StaggeredRevealState extends State<StaggeredReveal> {
  late CurvedAnimation _curve;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _build();
  }

  @override
  void didUpdateWidget(StaggeredReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.index != widget.index) {
      _curve.dispose();
      _build();
    }
  }

  void _build() {
    final start = (widget.index * AppMotion.stagger).clamp(0.0, 0.5);
    _curve = CurvedAnimation(
      parent: widget.animation,
      curve: Interval(start, start + 0.5, curve: AppMotion.ease),
    );
    _slide = Tween(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_curve);
  }

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
