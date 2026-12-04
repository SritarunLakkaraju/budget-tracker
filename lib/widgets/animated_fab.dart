import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'fx/press_scale.dart';

/// The "add transaction" button: a dusty-blue rounded square with a soft
/// shadow. It gives slightly under the finger, and the plus turns a quarter
/// turn as the sheet opens.
class AnimatedFab extends StatefulWidget {
  const AnimatedFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab> {
  double _turns = 0;

  void _handleTap() {
    HapticFeedback.lightImpact();
    setState(() => _turns += 0.25);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Add transaction',
      child: PressScale(
        pressedScale: 0.92,
        onTap: _handleTap,
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: context.isDarkMode ? 0.3 : 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedRotation(
            turns: _turns,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            child: Icon(Icons.add_rounded, size: 28, color: scheme.onPrimary),
          ),
        ),
      ),
    );
  }
}
