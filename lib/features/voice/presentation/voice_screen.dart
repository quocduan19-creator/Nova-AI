import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 8 - AI Voice (visual shell).
/// PLACEHOLDER: the waveform is a decorative animation and the transcript is
/// sample text. Microphone permission, speech-to-text and text-to-speech are
/// NOT implemented yet (Phase 5).
class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce && _c.isAnimating) _c.stop();

    return CosmicScaffold(
      showBack: false,
      scroll: false,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CosmicIconButton(icon: Icons.close_rounded, tooltip: 'Close', onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home)),
                CosmicIconButton(icon: Icons.history_rounded, tooltip: 'Voice history', onPressed: () => context.push(Routes.history)),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              '“Plan me a trip to Japan in November.”',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.4),
            ),
            const SizedBox(height: 10),
            Text('NOVA is listening…', style: TextStyle(fontSize: 14, color: p.text2)),
            const Spacer(),
            SizedBox(
              width: 230,
              height: 230,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: _RingsPainter(_c.value),
                  child: const Center(child: _MicOrb()),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 70,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  size: const Size(double.infinity, 70),
                  painter: _WavePainter(_c.value),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                CosmicChip('Recording', selected: true, icon: Icons.mic_rounded),
                CosmicChip('Voice: Aurora'),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CosmicIconButton(icon: Icons.keyboard_alt_outlined, tooltip: 'Type instead', onPressed: () => context.push(Routes.chat)),
                const SizedBox(width: 18),
                Semantics(
                  button: true,
                  label: 'Stop',
                  child: GestureDetector(
                    onTap: () => showComingSoon(context, 'Phase 5'),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: CosmicColors.primaryGradient,
                        boxShadow: [BoxShadow(color: CosmicColors.primary.o(.7), blurRadius: 22)],
                      ),
                      child: const Icon(Icons.stop_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                CosmicIconButton(icon: Icons.play_arrow_rounded, tooltip: 'Play response', onPressed: () => showComingSoon(context, 'Phase 5')),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Speech features need microphone permission (coming in Phase 5).',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: p.text3),
            ),
          ],
        ),
      ),
    );
  }
}

class _MicOrb extends StatelessWidget {
  const _MicOrb();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 132,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-.36, -.48),
          colors: [Color(0xFFD6CCFF), Color(0xFF8D74F2), Color(0xFF5A3FD8), Color(0xFF2A1C82)],
          stops: [0, .3, .62, 1],
        ),
        boxShadow: [
          BoxShadow(color: CosmicColors.primary.o(.75), blurRadius: 60, spreadRadius: 6),
          BoxShadow(color: CosmicColors.blue.o(.35), blurRadius: 110, spreadRadius: 16),
        ],
      ),
      child: const Icon(Icons.mic_rounded, size: 58, color: Colors.white),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final phase = (t + i / 3) % 1;
      final scale = .62 + phase * .66;
      canvas.drawCircle(
        c,
        size.width / 2 * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = CosmicColors.violet.o(.5 * (1 - phase)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.t != t;
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.t);
  final double t;
  static const _heights = [10.0, 22, 34, 26, 44, 30, 18, 38, 48, 28];

  @override
  void paint(Canvas canvas, Size size) {
    const bars = 31;
    const gap = 8.0;
    final total = bars * gap;
    final startX = (size.width - total) / 2 + gap / 2;
    final mid = size.height / 2;
    final paint = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [CosmicColors.violet, CosmicColors.blue],
      ).createShader(Offset.zero & size);
    for (var i = 0; i < bars; i++) {
      final wave = (1 + _sin((t * 2 - i * .09) * 6.2832)) / 2;
      final h = 10 + _heights[i % _heights.length] * wave;
      final x = startX + i * gap;
      canvas.drawLine(Offset(x, mid - h / 2), Offset(x, mid + h / 2), paint);
    }
  }

  double _sin(double x) {
    // Small local sine to avoid importing dart:math for one call site.
    x = x % 6.283185307179586;
    if (x > 3.141592653589793) x -= 6.283185307179586;
    final x3 = x * x * x;
    return x - x3 / 6 + x3 * x * x / 120 - x3 * x3 * x / 5040;
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t;
}
