import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';

/// The glowing Nova star: soft halo, four light rays and a bright core.
/// The halo and rays paint outside [size] on purpose, so place it where
/// overflow is acceptable (it never takes pointer input).
class NovaStar extends StatelessWidget {
  const NovaStar({super.key, this.size = 40, this.gold = false});

  final double size;

  /// Gold variant used on the Premium screens.
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final light = !context.cosmic.isDark;
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _NovaPainter(gold: gold, light: light),
          size: Size(size, size),
        ),
      ),
    );
  }
}

class _NovaPainter extends CustomPainter {
  _NovaPainter({required this.gold, required this.light});

  final bool gold;
  final bool light;

  List<Color> get _glowColors {
    if (gold) {
      return light
          ? [
              const Color(0xFFFFF6D6),
              CosmicColors.gold.o(.85),
              CosmicColors.goldDeep.o(.42),
              CosmicColors.primary.o(.12),
              CosmicColors.primary.o(0),
            ]
          : [
              CosmicColors.white.o(.95),
              CosmicColors.gold.o(.7),
              CosmicColors.goldDeep.o(.3),
              CosmicColors.primary.o(.12),
              CosmicColors.primary.o(0),
            ];
    }
    return light
        ? [
            CosmicColors.white,
            CosmicColors.violet.o(.55),
            CosmicColors.primary.o(.2),
            CosmicColors.primary.o(0),
          ]
        : [
            CosmicColors.white.o(.92),
            CosmicColors.violet.o(.62),
            CosmicColors.primary.o(.28),
            CosmicColors.blue.o(.10),
            CosmicColors.blue.o(0),
          ];
  }

  List<double> get _glowStops {
    if (gold) return [0, .10, .28, .46, .68];
    return light ? [0, .10, .28, .62] : [0, .09, .26, .44, .66];
  }

  Color get _rayColor {
    if (gold) return light ? const Color(0xCCC48612) : const Color(0xFFFFECBE);
    return light ? CosmicColors.primary.o(.55) : CosmicColors.white;
  }

  Color get _coreColor => gold ? const Color(0xFFFFF3CF) : CosmicColors.white;

  Color get _coreGlow => gold
      ? CosmicColors.goldDeep.o(.75)
      : (light ? CosmicColors.primary.o(.5) : CosmicColors.violet.o(.8));

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final glowR = r * 3.2;

    final glow = Paint()
      ..shader = RadialGradient(colors: _glowColors, stops: _glowStops)
          .createShader(Rect.fromCircle(center: c, radius: glowR));
    canvas.drawCircle(c, glowR, glow);

    void ray(double angle, double length, double opacity) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      final rect = Rect.fromCenter(center: Offset.zero, width: length, height: 2);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(colors: [
            _rayColor.o(0),
            _rayColor.o(opacity),
            _rayColor.o(0),
          ]).createShader(rect),
      );
      canvas.restore();
    }

    ray(0, size.width * 2, 1);
    ray(math.pi / 2, size.width * 2, 1);
    ray(math.pi / 4, size.width * 1.3, .45);
    ray(-math.pi / 4, size.width * 1.3, .45);

    canvas.drawCircle(
      c,
      r * .36,
      Paint()
        ..color = _coreGlow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .55),
    );
    canvas.drawCircle(c, r * .36, Paint()..color = _coreColor);
  }

  @override
  bool shouldRepaint(_NovaPainter old) => old.gold != gold || old.light != light;
}
