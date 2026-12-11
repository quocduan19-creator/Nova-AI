import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 9 - AI Vision (visual shell).
/// PLACEHOLDER: no camera, gallery, upload or image analysis yet (Phase 5).
/// The preview image is a drawn sample, not a user photo.
class VisionScreen extends StatelessWidget {
  const VisionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'AI Vision',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            borderColor: p.inputBorder,
            child: Column(
              children: [
                const SizedBox(height: 56, child: Center(child: NovaStar(size: 28))),
                const Text('Drop in an image to explore', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('JPG, PNG or WebP · up to 10 MB', style: TextStyle(fontSize: 13, color: p.text2)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: GradientButton(label: 'Camera', icon: Icons.photo_camera_outlined, onPressed: () => showComingSoon(context, 'Phase 5'))),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  label: 'Gallery',
                  icon: Icons.image_outlined,
                  style: GradientButtonStyle.ghost,
                  onPressed: () => showComingSoon(context, 'Phase 5'),
                ),
              ),
            ],
          ),
          const SectionTitle('Preview (sample)'),
          GlassCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(16), child: const SizedBox(height: 210, width: double.infinity, child: CustomPaint(painter: _SamplePhotoPainter()))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: .68,
                          minHeight: 8,
                          backgroundColor: CosmicColors.violet.o(.22),
                          valueColor: const AlwaysStoppedAnimation(CosmicColors.blue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('Uploading 68%', style: TextStyle(fontSize: 12.5, color: p.text3)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Ask about this image', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.text2)),
          const SizedBox(height: 7),
          AskBox(hint: 'What kind of landscape is this?', onSend: () => showComingSoon(context, 'Phase 5')),
          const SectionTitle('Result (sample)'),
          GlassCard(
            child: Text(
              'A stylized mountain landscape at dusk with a glowing sun on the horizon. The purple-to-pink gradient sky suggests a twilight scene.',
              style: const TextStyle(fontSize: 15, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _SamplePhotoPainter extends CustomPainter {
  const _SamplePhotoPainter();

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1C1250), Color(0xFF5A3FD8), Color(0xFFE58FC8)],
          stops: [0, .48, .8],
        ).createShader(Offset.zero & s),
    );
    canvas.drawCircle(
      Offset(s.width * .65, s.height * .5),
      26,
      Paint()
        ..shader = const RadialGradient(colors: [Colors.white, Color(0xFFFFD9A8), Color(0x00FFD9A8)], stops: [0, .55, 1])
            .createShader(Rect.fromCircle(center: Offset(s.width * .65, s.height * .5), radius: 40)),
    );
    final m1 = Path()
      ..moveTo(-s.width * .1, s.height)
      ..lineTo(s.width * .26, s.height * .56)
      ..lineTo(s.width * .66, s.height)
      ..close();
    canvas.drawPath(m1, Paint()..color = const Color(0xFF150D3A));
    final m2 = Path()
      ..moveTo(s.width * .3, s.height)
      ..lineTo(s.width * .82, s.height * .66)
      ..lineTo(s.width * 1.1, s.height)
      ..close();
    canvas.drawPath(m2, Paint()..color = const Color(0xFF0C0726));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
