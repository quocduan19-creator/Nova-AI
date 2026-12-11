import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';

/// Translucent "glass" surface: soft purple border, soft shadow, optional blur.
/// Set [blur] to 0 in long lists (BackdropFilter is costly on low-end phones).
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.onTap,
    this.borderColor,
    this.gradient,
    this.blur = 12,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Gradient? gradient;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final borderRadius = BorderRadius.circular(radius);

    Widget surface = Container(
      decoration: BoxDecoration(
        color: gradient == null ? p.card : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: Border.all(color: borderColor ?? p.cardBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (blur > 0) {
      surface = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: surface,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 30, offset: const Offset(0, 10)),
        ],
      ),
      child: surface,
    );
  }
}
