import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 16 - File Manager. Sample data (PLACEHOLDER) until Phase 6.
class FileManagerScreen extends StatelessWidget {
  const FileManagerScreen({super.key, this.state = ViewState.content});

  final ViewState state;

  static const _files = [
    (Icons.description_outlined, 'Q3-report.pdf', 'PDF · 2.4 MB'),
    (Icons.description_outlined, 'Contract-draft.pdf', 'PDF · 1.1 MB'),
    (Icons.image_outlined, 'mountain.jpg', 'Image · 860 KB'),
    (Icons.description_outlined, 'Lecture-notes.pdf', 'PDF · 5.0 MB'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'File Manager',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Storage', style: TextStyle(fontWeight: FontWeight.w700))),
                    Text('9.4 MB of 100 MB', style: TextStyle(fontSize: 12.5, color: p.text3)),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: .094,
                    minHeight: 10,
                    backgroundColor: CosmicColors.violet.o(.22),
                    valueColor: const AlwaysStoppedAnimation(CosmicColors.blue),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          StateSwitcher(
            state: state,
            emptyTitle: 'No files yet',
            emptyText: 'Documents and images you upload will be listed here.',
            emptyCta: 'Upload a PDF',
            onEmptyCta: () => context.push(Routes.document),
            onRetry: () => context.go(Routes.files),
            content: Column(
              children: [
                for (final f in _files) ...[
                  GlassRow(
                    leading: IconBadge(icon: f.$1, size: 38),
                    title: f.$2,
                    subtitle: f.$3,
                    trailing: CosmicIconButton(icon: Icons.delete_outline_rounded, tooltip: 'Delete', size: 38, onPressed: () => showComingSoon(context, 'Phase 6')),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
