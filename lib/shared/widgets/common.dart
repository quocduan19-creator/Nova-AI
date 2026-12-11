import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'glass_card.dart';

/// Shows an honest "not built yet" message for controls whose feature belongs to
/// a later phase. Keeps the UI clickable without pretending the feature works.
void showComingSoon(BuildContext context, String phase) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('Not implemented yet - planned for $phase.')));
}

/// Same snackbar as [showComingSoon], for real feedback ("Copied", save errors).
void showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Gradient-filled text inside a [TextSpan] (for brand words such as "NOVA").
TextSpan gradientSpan(BuildContext context, String text, {TextStyle? style}) {
  final dark = context.cosmic.isDark;
  final shader = LinearGradient(
    colors: dark
        ? const [CosmicColors.violet, CosmicColors.blue]
        : const [CosmicColors.primary, CosmicColors.blue],
  ).createShader(const Rect.fromLTWH(0, 0, 160, 30));
  return TextSpan(text: text, style: (style ?? const TextStyle()).copyWith(foreground: Paint()..shader = shader));
}

class CosmicIconButton extends StatelessWidget {
  const CosmicIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.glow = false,
    this.size = 42,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool glow;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPressed,
            child: Ink(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: p.solid,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder),
                boxShadow: glow
                    ? [BoxShadow(color: CosmicColors.primary.o(.55), blurRadius: 18)]
                    : null,
              ),
              child: Icon(icon, size: size * .52, color: p.text),
            ),
          ),
        ),
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.size = 44, this.gold = false});

  final IconData icon;
  final double size;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: gold ? CosmicColors.goldGradient : CosmicColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * .32),
        boxShadow: [
          BoxShadow(
            color: (gold ? CosmicColors.gold : CosmicColors.primary).o(.45),
            blurRadius: 16,
          ),
        ],
      ),
      child: Icon(icon, size: size * .5, color: gold ? CosmicColors.onGold : Colors.white),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.top = 22});

  final String text;
  final Widget? trailing;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class CosmicTag extends StatelessWidget {
  const CosmicTag(this.text, {super.key, this.gold = false});

  final String text;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final Color color = gold
        ? (p.isDark ? CosmicColors.gold : const Color(0xFF8A5A00))
        : (p.isDark ? CosmicColors.violet : const Color(0xFF4C35B8));
    final Color base = gold ? CosmicColors.gold : CosmicColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: base.o(gold ? .18 : .2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: (gold ? CosmicColors.gold : CosmicColors.violet).o(.4)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .3, color: color),
      ),
    );
  }
}

class CosmicChip extends StatelessWidget {
  const CosmicChip(this.label, {super.key, this.selected = false, this.icon, this.onTap});

  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final radius = BorderRadius.circular(999);
    final fg = selected ? Colors.white : p.text;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: selected ? CosmicColors.primaryGradient : null,
          color: selected ? null : p.solid,
          borderRadius: radius,
          border: selected ? null : Border.all(color: p.cardBorder),
          boxShadow: selected
              ? [BoxShadow(color: CosmicColors.primary.o(.5), blurRadius: 16)]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 15, color: fg), const SizedBox(width: 6)],
                  Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Single-line glass list row (title, optional subtitle, leading and trailing).
class GlassRow extends StatelessWidget {
  const GlassRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.titleColor,
    this.multilineSubtitle = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? titleColor;
  final bool multilineSubtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return GlassCard(
      blur: 0,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: titleColor ?? p.text),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      maxLines: multilineSubtitle ? 3 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: p.text3),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          if (showChevron) Icon(Icons.chevron_right_rounded, color: p.text3),
        ],
      ),
    );
  }
}

/// Switch row for settings screens. Local state only (placeholder: persistence
/// arrives with the preferences work in Phase 3/9).
class GlassSwitchRow extends StatefulWidget {
  const GlassSwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.initial = false,
    this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool initial;
  final ValueChanged<bool>? onChanged;

  @override
  State<GlassSwitchRow> createState() => _GlassSwitchRowState();
}

class _GlassSwitchRowState extends State<GlassSwitchRow> {
  late bool _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return GlassRow(
      leading: IconBadge(icon: widget.icon, size: 38),
      title: widget.title,
      subtitle: widget.subtitle,
      multilineSubtitle: true,
      trailing: Switch(
        value: _value,
        onChanged: (v) {
          setState(() => _value = v);
          widget.onChanged?.call(v);
        },
      ),
    );
  }
}

/// Rounded input with a glowing send button (Home, Chat, Vision, Document).
class AskBox extends StatelessWidget {
  const AskBox({
    super.key,
    required this.hint,
    required this.onSend,
    this.controller,
    this.readOnly = false,
    this.onTap,
  });

  final String hint;
  final VoidCallback onSend;
  final TextEditingController? controller;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: p.input,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.inputBorder, width: 1.5),
        boxShadow: [BoxShadow(color: CosmicColors.primary.o(.28), blurRadius: 24)],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              onTap: onTap,
              style: TextStyle(color: p.text, fontSize: 15.5),
              cursorColor: CosmicColors.violet,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: p.text3),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Send',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onSend,
                child: Ink(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: CosmicColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: CosmicColors.primary.o(.75), blurRadius: 20)],
                  ),
                  child: const Icon(Icons.send_rounded, size: 20, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
