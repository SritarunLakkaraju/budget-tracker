import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Tactile press feedback: the child eases down to [pressedScale] while a
/// finger is on it, then settles back on a soft, critically-damped spring
/// when released — no bounce, just a polished "give".
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> with SingleTickerProviderStateMixin {
  // 0 = at rest, 1 = fully pressed.
  late final AnimationController _c = AnimationController.unbounded(vsync: this);

  static const _spring = SpringDescription(mass: 1, stiffness: 420, damping: 40);

  void _to(double target) {
    _c.animateWith(SpringSimulation(_spring, _c.value, target, _c.velocity));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _to(1) : null,
      onTapUp: enabled ? (_) => _to(0) : null,
      onTapCancel: enabled ? () => _to(0) : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) => Transform.scale(
          scale: 1 - (1 - widget.pressedScale) * _c.value.clamp(0.0, 1.2),
          child: child,
        ),
      ),
    );
  }
}
