import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 12 - AI Writing (visual shell).
/// PLACEHOLDER: chips are visual only and nothing is generated yet (Phase 6).
/// The draft is sample text.
class WritingScreen extends StatelessWidget {
  const WritingScreen({super.key});

  static const _kinds = ['Email', 'Article', 'Social', 'Report', 'Grammar', 'Rewrite', 'Summarize', 'Tone'];
  static const _tones = ['Professional', 'Friendly', 'Concise', 'Persuasive'];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'AI Writing',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _kinds.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => CosmicChip(_kinds[i], selected: i == 0, onTap: () => showComingSoon(context, 'Phase 6')),
            ),
          ),
          const SizedBox(height: 18),
          Text('What should NOVA write?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.text2)),
          const SizedBox(height: 7),
          CosmicTextField(
            hint: 'Describe what you need…',
            minLines: 3,
            maxLines: 6,
            controller: TextEditingController(text: 'Polite email asking my landlord to fix the heater.'),
          ),
          Text('Tone', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.text2)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (var i = 0; i < _tones.length; i++) CosmicChip(_tones[i], selected: i == 0, onTap: () => showComingSoon(context, 'Phase 6'))],
          ),
          const SizedBox(height: 18),
          GradientButton(label: 'Generate', icon: Icons.auto_awesome_rounded, onPressed: () => showComingSoon(context, 'Phase 6')),
          const SectionTitle('Draft (sample)'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Subject: Heater repair request\n\nDear Mr. Lee,\nI hope you\'re well. The heater in my apartment stopped working earlier this week. Could you arrange a repair at your earliest convenience?\n\nThank you,\nAlex',
                  style: TextStyle(fontSize: 15, height: 1.65),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CosmicChip('Copy', icon: Icons.copy_rounded, onTap: () => showComingSoon(context, 'Phase 6')),
                    CosmicChip('Rewrite', icon: Icons.refresh_rounded, onTap: () => showComingSoon(context, 'Phase 6')),
                    CosmicChip('Edit', icon: Icons.edit_outlined, onTap: () => showComingSoon(context, 'Phase 6')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
