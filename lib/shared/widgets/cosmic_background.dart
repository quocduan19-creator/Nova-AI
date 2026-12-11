import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'nova_star.dart';

/// Which Nova composition sits on top of the shared cosmos.
enum CosmicBackgroundKind {
  /// Subtle star in the top-right corner (all regular screens).
  standard,

  /// Large centred star with orbits (Splash).
  hero,

  /// Gold star (Premium / Subscription).
  gold,
}

/// The ONE background used by every screen: deep-space gradient, nebula clouds,
/// a fixed star field and the Nova star. Static (no animation) on purpose:
/// it is cheap, readable and wrapped in a [RepaintBoundary].
class CosmicBackground extends StatelessWidget {
  const CosmicBackground({
    super.key,
    this.kind = CosmicBackgroundKind.standard,
    this.child,
  });

  final CosmicBackgroundKind kind;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return ColoredBox(
      color: p.bgA,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _CosmosPainter(p), size: Size.infinite),
          ),
          IgnorePointer(child: _novaLayer()),
          if (child != null) child!,
        ],
      ),
    );
  }

  Widget _novaLayer() {
    switch (kind) {
      case CosmicBackgroundKind.hero:
        return Align(
          alignment: const Alignment(0, -0.32),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              _orbit(250),
              _orbit(360),
              const NovaStar(size: 96),
            ],
          ),
        );
      case CosmicBackgroundKind.gold:
        return const Align(
          alignment: Alignment(0.84, -0.91),
          child: Opacity(opacity: .75, child: NovaStar(size: 30, gold: true)),
        );
      case CosmicBackgroundKind.standard:
        return const Align(
          alignment: Alignment(0.84, -0.91),
          child: Opacity(opacity: .7, child: NovaStar(size: 24)),
        );
    }
  }

  Widget _orbit(double diameter) => Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: CosmicColors.violet.o(.28)),
        ),
      );
}

class _Star {
  const _Star(this.x, this.y, this.radius, this.opacity);
  final double x, y, radius, opacity;
}

/// Deterministic star field (seeded) so the sky is identical on every screen.
final List<_Star> _stars = () {
  final rnd = math.Random(7);
  return List<_Star>.generate(110, (_) {
    final x = rnd.nextDouble();
    final y = rnd.nextDouble();
    final k = rnd.nextDouble();
    final radius = k < .1 ? 1.6 : (k < .5 ? 1.1 : .7);
    return _Star(x, y, radius, .25 + rnd.nextDouble() * .6);
  });
}();

class _CosmosPainter extends CustomPainter {
  _CosmosPainter(this.p);
  final CosmicPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Base: vertical deep-space gradient.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.bgB, p.bgA],
          stops: const [0, .72],
        ).createShader(rect),
    );

    // Nebula clouds (elliptical radial gradients).
    _blob(canvas, Offset(size.width * .5, -size.height * .08), size.width * 1.2,
        size.height * .55, p.nebula1);
    _blob(canvas, Offset(size.width * 1.05, size.height * .42), size.width * .75,
        size.height * .45, p.nebula2);
    _blob(canvas, Offset(-size.width * .08, size.height * .78), size.width * .7,
        size.height * .45, p.nebula3);

    // Stars.
    final paint = Paint();
    for (final s in _stars) {
      paint.color = p.star.o(s.opacity);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.radius, paint);
    }
  }

  void _blob(Canvas canvas, Offset center, double rx, double ry, Color color) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, ry / rx);
    canvas.drawCircle(
      Offset.zero,
      rx,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.o(0)],
          stops: const [0, .62],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: rx)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CosmosPainter old) => old.p.isDark != p.isDark;
}
