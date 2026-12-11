import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 15 - Search History. Sample data (PLACEHOLDER) until Phase 4.
class SearchHistoryScreen extends StatelessWidget {
  const SearchHistoryScreen({super.key, this.state = ViewState.content});

  final ViewState state;

  static const _queries = ['autumn Japan', 'debounce dart', 'Q3 report', 'heater email'];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Search History',
      actions: [
        if (state != ViewState.empty) CosmicChip('Clear all', onTap: () => showComingSoon(context, 'Phase 4')),
      ],
      body: StateSwitcher(
        state: state,
        emptyTitle: 'No searches yet',
        emptyText: 'Your conversation searches will appear here.',
        content: Column(
          children: [
            for (final q in _queries) ...[
              GlassRow(
                leading: const Icon(Icons.search_rounded, color: CosmicColors.violet, size: 22),
                title: q,
                trailing: CosmicIconButton(icon: Icons.close_rounded, tooltip: 'Remove', size: 36, onPressed: () => showComingSoon(context, 'Phase 4')),
              ),
              const SizedBox(height: 10),
            ],
            Text('Sample data', style: TextStyle(fontSize: 12, color: p.text3)),
          ],
        ),
      ),
    );
  }
}
