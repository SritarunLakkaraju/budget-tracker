import 'package:flutter/material.dart';

import '../utils/currency_formatter.dart';

/// A currency amount whose digits roll like an odometer: when the value
/// changes, each digit that changed scrolls vertically to its new value
/// (up when the amount grows, down when it shrinks), while unchanged digits
/// stay perfectly still. On first appearance, digits roll up from 0 with a
/// slight left-to-right stagger.
///
/// Digits use tabular figures so the number never jitters sideways.
class RollingCurrency extends StatefulWidget {
  const RollingCurrency({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  final double value;
  final TextStyle style;
  final Duration duration;

  @override
  State<RollingCurrency> createState() => _RollingCurrencyState();
}

class _RollingCurrencyState extends State<RollingCurrency> {
  bool _increasing = true;

  @override
  void didUpdateWidget(covariant RollingCurrency oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _increasing = widget.value > oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1.15,
    );
    final text = CurrencyFormatter.format(widget.value);
    final chars = text.characters.toList();

    // Key digits by their position from the right so "₹900" → "₹1,200"
    // lines up ones-with-ones, tens-with-tens.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < chars.length; i++)
            _RollingChar(
              key: ValueKey(chars.length - i),
              char: chars[i],
              style: style,
              increasing: _increasing,
              duration: widget.duration,
              initialDelay: Duration(milliseconds: 40 * i),
            ),
        ],
      ),
    );
  }
}

class _RollingChar extends StatefulWidget {
  const _RollingChar({
    super.key,
    required this.char,
    required this.style,
    required this.increasing,
    required this.duration,
    required this.initialDelay,
  });

  final String char;
  final TextStyle style;
  final bool increasing;
  final Duration duration;
  final Duration initialDelay;

  @override
  State<_RollingChar> createState() => _RollingCharState();
}

class _RollingCharState extends State<_RollingChar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late int _from;
  late int _to;

  static int? _digit(String c) {
    final d = c.codeUnitAt(0) - 48;
    return d >= 0 && d <= 9 ? d : null;
  }

  @override
  void initState() {
    super.initState();
    _to = _digit(widget.char) ?? 0;
    _from = 0;
    Future.delayed(widget.initialDelay, () {
      if (mounted) _c.forward(from: 0);
    });
  }

  @override
  void didUpdateWidget(covariant _RollingChar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _digit(widget.char);
    if (next != null && next != _to) {
      // Start from wherever the digit visually is right now.
      _from = _currentPosition().round() % 10;
      _to = next;
      _c.forward(from: 0);
    }
  }

  double _currentPosition() {
    var to = _to.toDouble();
    final from = _from.toDouble();
    // Roll the "odometer way": always forward when growing, backward when
    // shrinking, wrapping through 9→0 rather than reversing.
    if (widget.increasing && to < from) to += 10;
    if (!widget.increasing && to > from) to -= 10;
    return from + (to - from) * _t.value;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_digit(widget.char) == null) {
      return Text(widget.char, style: widget.style);
    }
    final painter = TextPainter(
      text: TextSpan(text: '0', style: widget.style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final h = painter.height;
    final w = painter.width;

    return SizedBox(
      width: w,
      height: h,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, _) {
            final pos = _currentPosition();
            final base = pos.floor();
            final frac = pos - base;
            Widget digit(int n, double dy) => Transform.translate(
                  offset: Offset(0, dy),
                  child: Text('${n % 10 < 0 ? n % 10 + 10 : n % 10}', style: widget.style),
                );
            // Current digit slides up and out as the next slides in below.
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                digit(base, -frac * h),
                if (frac > 0.001) digit(base + 1, (1 - frac) * h),
              ],
            );
          },
        ),
      ),
    );
  }
}
