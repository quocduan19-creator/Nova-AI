import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/providers/theme_provider.dart';
import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 18 - Settings. The theme switch is REAL (Riverpod); the other rows
/// are visual placeholders (Phase 3/9).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.cosmic;
    final mode = ref.watch(themeModeProvider);
    final isDark = mode != ThemeMode.light;

    return CosmicScaffold(
      title: 'Settings',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Appearance', top: 4),
          GlassRow(
            leading: const IconBadge(icon: Icons.dark_mode_outlined, size: 38),
            title: 'Dark cosmic mode',
            subtitle: 'Switch to the light cosmic look',
            trailing: Switch(
              value: isDark,
              onChanged: (v) => ref.read(themeModeProvider.notifier).set(v ? ThemeMode.dark : ThemeMode.light),
            ),
          ),
          const SectionTitle('General'),
          for (final r in const [
            (Icons.language_rounded, 'Language', 'English'),
            (Icons.auto_awesome_rounded, 'Default model', 'Fast'),
            (Icons.mic_rounded, 'Voice', 'Aurora'),
          ]) ...[
            GlassRow(
              leading: IconBadge(icon: r.$1, size: 38),
              title: r.$2,
              trailing: Text(r.$3, style: TextStyle(fontSize: 12.5, color: p.text3)),
              showChevron: true,
              onTap: () => showComingSoon(context, 'Phase 3'),
            ),
            const SizedBox(height: 10),
          ],
          const SectionTitle('Account', top: 12),
          GlassRow(
            leading: const IconBadge(icon: Icons.shield_outlined, size: 38),
            title: 'Privacy Settings',
            showChevron: true,
            onTap: () => context.push(Routes.privacy),
          ),
          const SizedBox(height: 10),
          GlassRow(
            leading: const IconBadge(icon: Icons.notifications_none_rounded, size: 38),
            title: 'Notifications',
            showChevron: true,
            onTap: () => context.push(Routes.notifications),
          ),
          const SizedBox(height: 22),
          Center(child: Text('NOVA AI · Prototype build', style: TextStyle(fontSize: 12.5, color: p.text3))),
        ],
      ),
    );
  }
}
