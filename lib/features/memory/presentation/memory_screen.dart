import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 13 - AI Memory (visual shell).
/// PLACEHOLDER: memories are sample data; add/edit/delete/clear and the on/off
/// switch do not persist (Phase 7). Real memory will only store approved items.
class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key});

  static const _memories = [
    ('I prefer concise answers', 'Preference'),
    ('I am learning Japanese', 'Interest'),
    ('I use Android and Flutter', 'Work'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'AI Memory',
      actions: [
        CosmicIconButton(icon: Icons.add_rounded, tooltip: 'Add memory', glow: true, onPressed: () => showComingSoon(context, 'Phase 7')),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GlassSwitchRow(
            icon: Icons.psychology_outlined,
            title: 'Memory',
            subtitle: 'NOVA only remembers what you approve.',
            initial: true,
          ),
          const SectionTitle('Saved memories (sample)'),
          for (final m in _memories) ...[
            GlassCard(
              blur: 0,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.$1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        CosmicTag(m.$2),
                      ],
                    ),
                  ),
                  CosmicIconButton(icon: Icons.edit_outlined, tooltip: 'Edit', size: 38, onPressed: () => showComingSoon(context, 'Phase 7')),
                  const SizedBox(width: 8),
                  CosmicIconButton(icon: Icons.delete_outline_rounded, tooltip: 'Delete', size: 38, onPressed: () => showComingSoon(context, 'Phase 7')),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 2, 14),
            child: Text(
              'Sensitive details (health, finances, passwords) are never saved automatically.',
              style: TextStyle(fontSize: 12.5, color: p.text3),
            ),
          ),
          GradientButton(
            label: 'Clear all memory',
            icon: Icons.delete_outline_rounded,
            style: GradientButtonStyle.danger,
            onPressed: () => showComingSoon(context, 'Phase 7'),
          ),
        ],
      ),
    );
  }
}
