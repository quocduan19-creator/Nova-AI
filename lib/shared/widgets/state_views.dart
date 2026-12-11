import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'common.dart';
import 'glass_card.dart';
import 'gradient_button.dart';
import 'nova_star.dart';

/// Screen data state. Every list screen renders all four the same way.
enum ViewState {
  content,
  loading,
  empty,
  error;

  /// Parses `?state=` (design-review preview only; real data states arrive with
  /// the repositories in Phase 3+).
  static ViewState parse(String? value) =>
      ViewState.values.firstWhere((e) => e.name == value, orElse: () => ViewState.content);
}

/// Chooses between loading, empty, error and real content.
class StateSwitcher extends StatelessWidget {
  const StateSwitcher({
    super.key,
    required this.state,
    required this.content,
    this.emptyTitle = 'Nothing here yet',
    this.emptyText = '',
    this.emptyCta,
    this.onEmptyCta,
    this.onRetry,
  });

  final ViewState state;
  final Widget content;
  final String emptyTitle;
  final String emptyText;
  final String? emptyCta;
  final VoidCallback? onEmptyCta;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case ViewState.loading:
        return const CosmicLoadingList();
      case ViewState.empty:
        return CosmicEmptyState(title: emptyTitle, text: emptyText, ctaLabel: emptyCta, onCta: onEmptyCta);
      case ViewState.error:
        return CosmicErrorState(onRetry: onRetry);
      case ViewState.content:
        return content;
    }
  }
}

class CosmicLoadingList extends StatefulWidget {
  const CosmicLoadingList({super.key, this.count = 4});

  final int count;

  @override
  State<CosmicLoadingList> createState() => _CosmicLoadingListState();
}

class _CosmicLoadingListState extends State<CosmicLoadingList> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: FadeTransition(
        opacity: Tween<double>(begin: .45, end: 1).animate(_c),
        child: Column(
          children: [
            for (var i = 0; i < widget.count; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: GlassCard(blur: 0, child: SizedBox(height: 32, width: double.infinity)),
              ),
          ],
        ),
      ),
    );
  }
}

class CosmicEmptyState extends StatelessWidget {
  const CosmicEmptyState({super.key, required this.title, required this.text, this.ctaLabel, this.onCta});

  final String title;
  final String text;
  final String? ctaLabel;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 90, child: Center(child: NovaStar(size: 26))),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          if (text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.5, color: p.text2)),
            ),
          if (ctaLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: GradientButton(label: ctaLabel!, onPressed: onCta, compact: true, expand: false),
            ),
        ],
      ),
    );
  }
}

class CosmicErrorState extends StatelessWidget {
  const CosmicErrorState({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const IconBadge(icon: Icons.warning_amber_rounded, size: 48),
            const SizedBox(height: 12),
            const Text('Something went wrong', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              "We couldn't load this. Check your connection and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.5, color: p.text2),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              compact: true,
              expand: false,
              onPressed: onRetry ?? () => showComingSoon(context, 'Phase 3'),
            ),
          ],
        ),
      ),
    );
  }
}
