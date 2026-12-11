import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 17 - User Profile. Name/email are sample data (PLACEHOLDER, Phase 3).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _menu = [
    (Icons.bar_chart_rounded, 'Usage Statistics', Routes.usage),
    (Icons.folder_outlined, 'File Manager', Routes.files),
    (Icons.psychology_outlined, 'AI Memory', Routes.memory),
    (Icons.notifications_none_rounded, 'Notifications', Routes.notifications),
    (Icons.shield_outlined, 'Privacy Settings', Routes.privacy),
    (Icons.tune_rounded, 'Settings', Routes.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Profile',
      showBack: false,
      hasNavBar: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: CosmicColors.primaryGradient,
                    border: Border.all(color: CosmicColors.violet.o(.5), width: 2),
                    boxShadow: [BoxShadow(color: CosmicColors.primary.o(.5), blurRadius: 16)],
                  ),
                  child: const Text('AC', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 12),
                const Text('Alex Carter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                Text('alex@example.com', style: TextStyle(color: p.text2)),
                const SizedBox(height: 10),
                const CosmicTag('FREE PLAN'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            blur: 0,
            padding: const EdgeInsets.all(14),
            borderColor: CosmicColors.gold.o(.45),
            gradient: LinearGradient(colors: [CosmicColors.primary.o(.35), CosmicColors.blue.o(.16)]),
            onTap: () => context.push(Routes.subscription),
            child: const Row(
              children: [
                IconBadge(icon: Icons.workspace_premium_rounded, gold: true),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Upgrade to Premium', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text('Advanced models & higher limits', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final m in _menu) ...[
            GlassRow(
              leading: IconBadge(icon: m.$1, size: 38),
              title: m.$2,
              showChevron: true,
              onTap: () => context.push(m.$3),
            ),
            const SizedBox(height: 10),
          ],
          GlassRow(
            leading: Icon(Icons.logout_rounded, color: p.danger),
            title: 'Sign out',
            titleColor: p.danger,
            onTap: () => context.go(Routes.login),
          ),
        ],
      ),
    );
  }
}
