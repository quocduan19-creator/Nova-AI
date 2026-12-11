import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

class _Feature {
  const _Feature(this.icon, this.title, this.subtitle, this.route);
  final IconData icon;
  final String title, subtitle, route;
}

const _features = <_Feature>[
  _Feature(Icons.chat_bubble_outline_rounded, 'AI Chat', 'Ask anything', Routes.chat),
  _Feature(Icons.mic_rounded, 'AI Voice', 'Talk naturally', Routes.voice),
  _Feature(Icons.image_outlined, 'AI Vision', 'Understand images', Routes.vision),
  _Feature(Icons.description_outlined, 'AI Document', 'Summarize PDFs', Routes.document),
  _Feature(Icons.translate_rounded, 'Translator', 'Any language', Routes.translator),
  _Feature(Icons.edit_outlined, 'AI Writing', 'Emails & more', Routes.writing),
];

/// Screen 6 - Home Dashboard: welcome, AI input, feature cards, recent
/// conversations, Premium section. Sample content is PLACEHOLDER data.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      showBack: false,
      hasNavBar: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 18),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: CosmicColors.primaryGradient,
                    border: Border.all(color: CosmicColors.violet.o(.5), width: 2),
                    boxShadow: [BoxShadow(color: CosmicColors.primary.o(.5), blurRadius: 16)],
                  ),
                  child: const Text('AC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Good evening', style: TextStyle(fontSize: 12.5, color: p.text3)),
                      const Text('Alex Carter', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                CosmicIconButton(
                  icon: Icons.notifications_none_rounded,
                  tooltip: 'Notifications',
                  onPressed: () => context.push(Routes.notifications),
                ),
              ],
            ),
          ),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, height: 1.2),
              children: [
                const TextSpan(text: 'What can '),
                gradientSpan(context, 'NOVA'),
                const TextSpan(text: ' help\nyou with today?'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AskBox(
            hint: 'Ask NOVA anything…',
            readOnly: true,
            onTap: () => context.push(Routes.chat),
            onSend: () => context.push(Routes.chat),
          ),
          const SectionTitle('AI features'),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 520 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _features.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 124,
                ),
                itemBuilder: (context, i) {
                  final f = _features[i];
                  return GlassCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => context.push(f.route),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconBadge(icon: f.icon),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f.title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(f.subtitle, style: TextStyle(fontSize: 12.5, color: p.text3)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          SectionTitle(
            'Recent conversations',
            trailing: TextButton(onPressed: () => context.go(Routes.history), child: const Text('View all')),
          ),
          GlassRow(
            leading: const IconBadge(icon: Icons.chat_bubble_outline_rounded, size: 38),
            title: 'Plan a trip to Japan',
            subtitle: 'Best time to see autumn colors…',
            trailing: Text('2m ago', style: TextStyle(fontSize: 12.5, color: p.text3)),
            onTap: () => context.push(Routes.chat),
          ),
          const SizedBox(height: 10),
          GlassRow(
            leading: const IconBadge(icon: Icons.chat_bubble_outline_rounded, size: 38),
            title: 'Summarize Q3 report',
            subtitle: 'The report highlights three…',
            trailing: Text('Yesterday', style: TextStyle(fontSize: 12.5, color: p.text3)),
            onTap: () => context.push(Routes.chat),
          ),
          const SizedBox(height: 22),
          GlassCard(
            padding: const EdgeInsets.all(18),
            borderColor: CosmicColors.gold.o(.45),
            gradient: LinearGradient(colors: [CosmicColors.primary.o(.35), CosmicColors.blue.o(.16)]),
            onTap: () => context.push(Routes.subscription),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CosmicTag('PREMIUM', gold: true),
                          const SizedBox(height: 8),
                          const Text('Unlock the full power of NOVA', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text('Advanced models, more documents, higher limits.', style: TextStyle(fontSize: 13, color: p.text3)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 60, height: 60, child: Center(child: NovaStar(size: 30, gold: true))),
                  ],
                ),
                const SizedBox(height: 14),
                GradientButton(
                  label: 'Upgrade to Premium',
                  icon: Icons.workspace_premium_rounded,
                  style: GradientButtonStyle.gold,
                  compact: true,
                  onPressed: () => context.push(Routes.subscription),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
