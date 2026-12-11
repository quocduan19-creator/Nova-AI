import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';

enum GradientButtonStyle { primary, ghost, gold, danger }

/// Purple gradient button with a soft glow (primary action).
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = GradientButtonStyle.primary,
    this.compact = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GradientButtonStyle style;
  final bool compact;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final radius = BorderRadius.circular(compact ? 13 : 16);

    late final Color fg;
    Gradient? gradient;
    Color? fill;
    Border? border;
    List<BoxShadow>? shadow;

    switch (style) {
      case GradientButtonStyle.primary:
        fg = Colors.white;
        gradient = CosmicColors.primaryGradient;
        shadow = [BoxShadow(color: CosmicColors.primary.o(.5), blurRadius: 26)];
      case GradientButtonStyle.gold:
        fg = CosmicColors.onGold;
        gradient = CosmicColors.goldGradient;
        shadow = [BoxShadow(color: CosmicColors.gold.o(.42), blurRadius: 26)];
      case GradientButtonStyle.ghost:
        fg = p.text;
        fill = p.solid;
        border = Border.all(color: p.inputBorder);
      case GradientButtonStyle.danger:
        fg = p.danger;
        border = Border.all(color: p.danger);
    }

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: compact ? 18 : 20, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 14 : 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: gradient,
            color: fill,
            borderRadius: radius,
            border: border,
            boxShadow: shadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: compact ? 40 : 52),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 20),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
