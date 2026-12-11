import 'package:flutter/material.dart';

import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 21 - Privacy Settings. PLACEHOLDER: switches are local only and
/// export/delete do nothing yet (Phase 3/9).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Privacy Settings',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GlassSwitchRow(icon: Icons.psychology_outlined, title: 'AI memory', subtitle: 'Let NOVA remember approved preferences', initial: true),
          const SizedBox(height: 10),
          const GlassSwitchRow(icon: Icons.bar_chart_rounded, title: 'Analytics', subtitle: 'Help improve NOVA with usage analytics'),
          const SizedBox(height: 10),
          const GlassSwitchRow(icon: Icons.history_rounded, title: 'Save chat history', subtitle: 'Store conversations in your account', initial: true),
          const SectionTitle('Your data'),
          GlassRow(
            leading: const IconBadge(icon: Icons.download_rounded, size: 38),
            title: 'Export my data',
            showChevron: true,
            onTap: () => showComingSoon(context, 'Phase 9'),
          ),
          const SizedBox(height: 22),
          GradientButton(
            label: 'Delete account and data',
            icon: Icons.delete_outline_rounded,
            style: GradientButtonStyle.danger,
            onPressed: () => showComingSoon(context, 'Phase 3'),
          ),
          const SizedBox(height: 10),
          Text(
            'This will permanently delete your conversations, files and memories.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: p.text3),
          ),
        ],
      ),
    );
  }
}
