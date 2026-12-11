import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/features/chat/application/chat_controller.dart';
import 'package:nova_ai/features/chat/domain/chat_models.dart';
import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 14 - Chat History. Lists the user's real conversations from Firestore
/// (same rows / sections / state views as before). Tapping a row re-opens it in Chat.
/// `?state=loading|empty|error` still forces a state view for design review.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, this.state = ViewState.content});

  final ViewState state;

  Widget _rows(BuildContext context, List<ConversationSummary> items) => Column(
        children: [
          for (final c in items) ...[
            GlassRow(
              leading: const IconBadge(icon: Icons.chat_bubble_outline_rounded, size: 38),
              title: c.title,
              subtitle: c.preview,
              showChevron: true,
              onTap: () => context.push('${Routes.chat}?c=${c.id}'),
            ),
            const SizedBox(height: 10),
          ],
        ],
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(conversationsProvider);
    final items = async.valueOrNull ?? const <ConversationSummary>[];

    var effective = state;
    if (state == ViewState.content) {
      if (async.hasError && !async.hasValue) {
        effective = ViewState.error;
      } else if (async.isLoading && !async.hasValue) {
        effective = ViewState.loading;
      } else if (items.isEmpty) {
        effective = ViewState.empty;
      }
    }

    final startOfToday = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final today = items.where((c) => !c.updatedAt.isBefore(startOfToday)).toList();
    final earlier = items.where((c) => c.updatedAt.isBefore(startOfToday)).toList();

    return CosmicScaffold(
      title: 'Chat History',
      showBack: false,
      hasNavBar: true,
      actions: [
        CosmicIconButton(icon: Icons.history_rounded, tooltip: 'Search history', onPressed: () => context.push(Routes.searchHistory)),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CosmicTextField(hint: 'Search conversations', icon: Icons.search_rounded),
          StateSwitcher(
            state: effective,
            emptyTitle: 'No conversations yet',
            emptyText: 'Start a chat and it will show up here.',
            emptyCta: 'New chat',
            onEmptyCta: () => context.push(Routes.chat),
            onRetry: () => ref.invalidate(conversationsProvider),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (today.isNotEmpty) ...[
                  const SectionTitle('Today', top: 6),
                  _rows(context, today),
                ],
                if (earlier.isNotEmpty) ...[
                  SectionTitle('Earlier', top: today.isEmpty ? 6 : 12),
                  _rows(context, earlier),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
