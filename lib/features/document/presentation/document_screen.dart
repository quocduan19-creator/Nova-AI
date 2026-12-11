import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 10 - AI Document (visual shell).
/// PLACEHOLDER: no PDF picking, upload, extraction, summary or Q&A yet (Phase 6).
/// File names and summary text are sample data.
class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'AI Document',
      actions: [
        CosmicIconButton(icon: Icons.upload_rounded, tooltip: 'Upload PDF', glow: true, onPressed: () => showComingSoon(context, 'Phase 6')),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            borderColor: p.inputBorder,
            child: Column(
              children: [
                const IconBadge(icon: Icons.description_outlined, size: 52),
                const SizedBox(height: 10),
                const Text('Upload a PDF', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Extract, summarize and ask questions', style: TextStyle(fontSize: 13, color: p.text2)),
                const SizedBox(height: 14),
                GradientButton(label: 'Choose file', icon: Icons.upload_rounded, compact: true, expand: false, onPressed: () => showComingSoon(context, 'Phase 6')),
              ],
            ),
          ),
          const SectionTitle('Summary (sample)'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    IconBadge(icon: Icons.description_outlined, size: 38),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Q3-report.pdf', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          Text('12 pages · Ready', style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                    CosmicTag('READY'),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Revenue grew 12% quarter over quarter, driven by subscriptions. Three risks are flagged: supply costs, churn in the free tier, and regional regulation.',
                  style: TextStyle(fontSize: 15, height: 1.55),
                ),
              ],
            ),
          ),
          const SectionTitle('Ask this document'),
          AskBox(hint: 'e.g. What are the main risks?', onSend: () => showComingSoon(context, 'Phase 6')),
          const SectionTitle('Document history (sample)'),
          for (final d in const [('Contract-draft.pdf', '8 pages · Ready'), ('Lecture-notes.pdf', 'Processing…')]) ...[
            GlassRow(
              leading: const IconBadge(icon: Icons.description_outlined, size: 38),
              title: d.$1,
              subtitle: d.$2,
              trailing: CosmicIconButton(icon: Icons.delete_outline_rounded, tooltip: 'Delete', size: 38, onPressed: () => showComingSoon(context, 'Phase 6')),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
