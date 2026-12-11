import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 22 - Notification Center. Sample data (PLACEHOLDER) until Phase 3+.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.state = ViewState.content});

  final ViewState state;

  static const _items = [
    ('Welcome to NOVA AI', 'Your cosmic assistant is ready.', 'Just now', true),
    ('Document ready', 'Q3-report.pdf has been summarized.', '1h ago', true),
    ('Usage reminder', "You used 80% of today's messages.", 'Yesterday', false),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Notifications',
      actions: [
        if (state == ViewState.content) CosmicChip('Mark all read', onTap: () => showComingSoon(context, 'Phase 3')),
      ],
      body: StateSwitcher(
        state: state,
        emptyTitle: "You're all caught up",
        emptyText: 'New notifications will appear here.',
        content: Column(
          children: [
            for (final n in _items) ...[
              GlassRow(
                leading: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: n.$4 ? CosmicColors.blue : Colors.transparent,
                    boxShadow: n.$4 ? [BoxShadow(color: CosmicColors.blue.o(.8), blurRadius: 8)] : null,
                  ),
                ),
                title: n.$1,
                subtitle: n.$2,
                trailing: Text(n.$3, style: TextStyle(fontSize: 12.5, color: p.text3)),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
