import 'package:flutter/material.dart';

import 'package:nova_ai/constants/brand.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 19 - Subscription / Premium: gold Nova star, plan cards, purple + gold
/// accents. PLACEHOLDER: no billing yet (Phase 8); the price is intentionally
/// not shown because it will come from Google Play at checkout.
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final goldText = p.isDark ? CosmicColors.gold : const Color(0xFF8A5A00);

    Widget feature(String text, Color check) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_rounded, size: 20, color: check),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 14.5, height: 1.4))),
            ],
          ),
        );

    return CosmicScaffold(
      title: 'Premium',
      kind: CosmicBackgroundKind.gold,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 190, child: Center(child: NovaStar(size: 70, gold: true))),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, height: 1.2),
              children: [
                const TextSpan(text: 'Shine '),
                TextSpan(text: 'brighter', style: TextStyle(color: goldText)),
                const TextSpan(text: ' with Premium'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(Brand.slogan, textAlign: TextAlign.center, style: TextStyle(color: p.text2)),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Free', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                Text('Your current plan', style: TextStyle(fontSize: 12.5, color: p.text3)),
                const SizedBox(height: 8),
                feature('Limited daily AI messages', p.ok),
                feature('Basic AI models', p.ok),
                feature('3 documents per month', p.ok),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            borderColor: CosmicColors.gold.o(.7),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [CosmicColors.primary.o(.32), CosmicColors.gold.o(.10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(child: Text('Premium', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
                    CosmicTag('BEST VALUE', gold: true),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text('Price is shown by Google Play at checkout', style: TextStyle(fontSize: 12.5, color: p.text3)),
                ),
                feature('Much higher usage limits', goldText),
                feature('Advanced AI models', goldText),
                feature('More document processing', goldText),
                feature('Extended AI features', goldText),
                feature('Extra personalization', goldText),
                const SizedBox(height: 12),
                GradientButton(
                  label: 'Upgrade to Premium',
                  icon: Icons.workspace_premium_rounded,
                  style: GradientButtonStyle.gold,
                  onPressed: () => showComingSoon(context, 'Phase 8'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Billing is not connected yet. No purchase can be made in this build.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: p.text3),
          ),
        ],
      ),
    );
  }
}
