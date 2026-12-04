import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// The app's standard panel: a card-colored surface with a hairline border
/// and a soft, low shadow. Optionally tinted with a whisper of [tint].
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.tint,
    this.onTap,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final money = context.moneyColors;
    final borderRadius = BorderRadius.circular(radius);
    final fill = tint == null
        ? money.card
        : Color.alphaBlend(tint!.withValues(alpha: context.isDarkMode ? 0.08 : 0.05), money.card);

    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(borderRadius: borderRadius, onTap: onTap, child: content),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: borderRadius,
        border: Border.all(color: money.cardBorder),
        boxShadow: softShadow(context),
      ),
      child: content,
    );
  }
}

/// A section heading with an optional trailing action.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
