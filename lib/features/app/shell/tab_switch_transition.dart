import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Soft fade + scale when the active tab index changes 
class TabSwitchTransition extends StatefulWidget {
  const TabSwitchTransition({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  static const Duration duration = Duration(milliseconds: 220);

  @override
  State<TabSwitchTransition> createState() => _TabSwitchTransitionState();
}

class _TabSwitchTransitionState extends State<TabSwitchTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: TabSwitchTransition.duration,
    value: 1,
  );

  late final Animation<double> _fade = CurveTween(
    curve: Curves.easeOutQuad,
  ).animate(_controller);

  late final Animation<double> _scale = Tween<double>(begin: 0.9, end: 1)
      .chain(CurveTween(curve: Curves.easeOutQuad))
      .animate(_controller);

  int? _animatingToIndex;

  @override
  void didUpdateWidget(covariant TabSwitchTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;

    // Parent updates before the shell mounts a not-yet-visited branch
    // Navigator. Hold at 0 and start after that frame so the first visit
    // animates real content instead of an empty placeholder.
    final targetIndex = widget.index;
    _animatingToIndex = targetIndex;
    _controller.value = 0;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _animatingToIndex != targetIndex) return;
      _controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
