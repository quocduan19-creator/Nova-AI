import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 11 - AI Translator (visual shell).
/// PLACEHOLDER: no language detection or translation yet (Phase 6). The result
/// card shows sample text.
class TranslatorScreen extends StatelessWidget {
  const TranslatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'AI Translator',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Center(child: CosmicChip('Detect language', icon: Icons.search_rounded, onTap: () => showComingSoon(context, 'Phase 6')))),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Swap languages',
                child: GestureDetector(
                  onTap: () => showComingSoon(context, 'Phase 6'),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: CosmicColors.primaryGradient,
                      boxShadow: [BoxShadow(color: CosmicColors.primary.o(.7), blurRadius: 18)],
                    ),
                    child: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Center(child: CosmicChip('Vietnamese', selected: true, onTap: () => showComingSoon(context, 'Phase 6')))),
            ],
          ),
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('English (detected)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.text2)),
                const SizedBox(height: 8),
                TextField(
                  minLines: 3,
                  maxLines: 5,
                  controller: TextEditingController(text: 'Where is the nearest train station?'),
                  style: TextStyle(color: p.text, fontSize: 15.5),
                  cursorColor: CosmicColors.violet,
                  decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GradientButton(label: 'Translate', icon: Icons.translate_rounded, onPressed: () => showComingSoon(context, 'Phase 6')),
          const SizedBox(height: 14),
          GlassCard(
            borderColor: p.inputBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CosmicTag('VIETNAMESE (SAMPLE)'),
                    const Spacer(),
                    CosmicIconButton(icon: Icons.copy_rounded, tooltip: 'Copy translation', size: 36, onPressed: () => showComingSoon(context, 'Phase 6')),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Ga tàu gần nhất ở đâu?', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, height: 1.45)),
                const Divider(height: 28),
                Text('CONTEXT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .4, color: p.text3)),
                const SizedBox(height: 4),
                Text(
                  '“Ga tàu” is the common word for a train station. A polite version adds “ạ” at the end.',
                  style: TextStyle(fontSize: 14, height: 1.5, color: p.text2),
                ),
              ],
            ),
          ),
          const SectionTitle('History (sample)'),
          for (final h in const [('Good morning', 'Chào buổi sáng'), ('Thank you very much', 'Cảm ơn bạn rất nhiều')]) ...[
            GlassRow(title: h.$1, subtitle: h.$2, showChevron: true),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
