import 'package:flutter/material.dart';

/// Brand colour tokens (single source of truth).
abstract final class CosmicColors {
  static const deepSpace = Color(0xFF090719);
  static const darkPurple = Color(0xFF17102F);
  static const primary = Color(0xFF7257E8);
  static const violet = Color(0xFFA895F5);
  static const blue = Color(0xFF526BFF);
  static const white = Color(0xFFFFFFFF);

  // Premium accents
  static const gold = Color(0xFFF5C76B);
  static const goldDeep = Color(0xFFE0A93B);
  static const onGold = Color(0xFF2A1A05);

  // Original light-mode spec colours
  static const lightBg = Color(0xFFF8F9FC);
  static const lightText = Color(0xFF202033);

  static const dangerDark = Color(0xFFFF7B8A);
  static const dangerLight = Color(0xFFC4324A);
  static const okDark = Color(0xFF6FE3B0);
  static const okLight = Color(0xFF12805A);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, blue],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, goldDeep],
  );
}

extension ColorOpacityX on Color {
  /// Returns this colour with the given opacity (0..1), without deprecated APIs.
  Color o(double opacity) =>
      withAlpha((opacity * 255).round().clamp(0, 255).toInt());
}

/// Theme-dependent surfaces. Registered as a [ThemeExtension] so every widget
/// reads the same palette via `context.cosmic`.
@immutable
class CosmicPalette extends ThemeExtension<CosmicPalette> {
  const CosmicPalette({
    required this.isDark,
    required this.bgA,
    required this.bgB,
    required this.text,
    required this.text2,
    required this.text3,
    required this.card,
    required this.cardStrong,
    required this.cardBorder,
    required this.input,
    required this.inputBorder,
    required this.solid,
    required this.navBg,
    required this.star,
    required this.nebula1,
    required this.nebula2,
    required this.nebula3,
    required this.shadow,
    required this.danger,
    required this.ok,
  });

  final bool isDark;
  final Color bgA, bgB;
  final Color text, text2, text3;
  final Color card, cardStrong, cardBorder;
  final Color input, inputBorder, solid, navBg;
  final Color star, nebula1, nebula2, nebula3;
  final Color shadow, danger, ok;

  static const dark = CosmicPalette(
    isDark: true,
    bgA: CosmicColors.deepSpace,
    bgB: CosmicColors.darkPurple,
    text: Color(0xFFFFFFFF),
    text2: Color(0xC2FFFFFF),
    text3: Color(0x8FFFFFFF),
    card: Color(0x12FFFFFF),
    cardStrong: Color(0x1FFFFFFF),
    cardBorder: Color(0x42A895F5),
    input: Color(0xD1160F38),
    inputBorder: Color(0x8CA895F5),
    solid: Color(0xCC221952),
    navBg: Color(0xD10E0A23),
    star: Color(0xFFFFFFFF),
    nebula1: Color(0x577257E8),
    nebula2: Color(0x42526BFF),
    nebula3: Color(0x29A895F5),
    shadow: Color(0x80050312),
    danger: CosmicColors.dangerDark,
    ok: CosmicColors.okDark,
  );

  static const light = CosmicPalette(
    isDark: false,
    bgA: CosmicColors.lightBg,
    bgB: Color(0xFFECE8FB),
    text: CosmicColors.lightText,
    text2: Color(0xFF4B4B63),
    text3: Color(0xFF6B6B80),
    card: Color(0xC7FFFFFF),
    cardStrong: Color(0xF2FFFFFF),
    cardBorder: Color(0x387257E8),
    input: Color(0xF5FFFFFF),
    inputBorder: Color(0x737257E8),
    solid: Color(0xF2FFFFFF),
    navBg: Color(0xE0FFFFFF),
    star: CosmicColors.primary,
    nebula1: Color(0x337257E8),
    nebula2: Color(0x26526BFF),
    nebula3: Color(0x38A895F5),
    shadow: Color(0x297257E8),
    danger: CosmicColors.dangerLight,
    ok: CosmicColors.okLight,
  );

  @override
  CosmicPalette copyWith() => this;

  @override
  CosmicPalette lerp(ThemeExtension<CosmicPalette>? other, double t) {
    if (other is! CosmicPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension CosmicContext on BuildContext {
  CosmicPalette get cosmic =>
      Theme.of(this).extension<CosmicPalette>() ?? CosmicPalette.dark;
}
