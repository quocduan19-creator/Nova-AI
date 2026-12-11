import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';

/// Clearly visible input field for the cosmic theme (high-contrast fill + border).
class CosmicTextField extends StatelessWidget {
  const CosmicTextField({
    super.key,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.controller,
    this.minLines,
    this.maxLines = 1,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final String hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final int? minLines;
  final int? maxLines;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    OutlineInputBorder border(Color color, [double width = 1.5]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return Padding(
      padding: margin,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        minLines: obscure ? 1 : minLines,
        maxLines: obscure ? 1 : maxLines,
        style: TextStyle(color: p.text, fontSize: 15.5),
        cursorColor: CosmicColors.violet,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.text3),
          filled: true,
          fillColor: p.input,
          prefixIcon: icon == null ? null : Icon(icon, size: 20, color: CosmicColors.violet),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          enabledBorder: border(p.inputBorder),
          focusedBorder: border(CosmicColors.violet, 2),
          border: border(p.inputBorder),
        ),
      ),
    );
  }
}
