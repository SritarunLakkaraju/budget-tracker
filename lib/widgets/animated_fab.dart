import 'package:flutter/material.dart';

/// The Home screen's "add transaction" FAB. Scales down and rotates a
/// quarter turn on press, then springs back — a small tactile flourish
/// on top of the standard Material ripple.
class AnimatedFab extends StatefulWidget {
  const AnimatedFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    lowerBound: 0,
    upperBound: 1,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.forward();
    await _controller.reverse();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1 - (_controller.value * 0.15);
        final turns = _controller.value * 0.125; // eighth turn, snappy not silly
        return Transform.scale(
          scale: scale,
          child: Transform.rotate(
            angle: turns * 6.28318,
            child: child,
          ),
        );
      },
      child: FloatingActionButton(
        onPressed: _handleTap,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}
