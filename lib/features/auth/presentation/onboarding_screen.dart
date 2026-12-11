import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

class _Step {
  const _Step(this.lead, this.accent, this.tail, this.text, this.icon);
  final String lead, accent, tail, text;
  final IconData icon;
}

const _steps = <_Step>[
  _Step('Meet ', 'NOVA', '', 'A star that suddenly shines brighter. Your AI assistant for chat, voice, vision and more.', Icons.auto_awesome_rounded),
  _Step('Everything in ', 'one AI', '', 'Ask, translate, write, summarize documents and understand images in one place.', Icons.language_rounded),
  _Step('You stay ', 'in control', '', 'Memory is optional and fully editable. Your data stays private and deletable.', Icons.shield_outlined),
];

/// Screen 2 - Onboarding (3 steps).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _index = 0;

  void _next() {
    if (_index >= _steps.length - 1) {
      context.go(Routes.login);
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final step = _steps[_index];

    return CosmicScaffold(
      scroll: false,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: CosmicChip('Skip', onTap: () => context.go(Routes.login)),
            ),
            const SizedBox(height: 40),
            const SizedBox(height: 160, child: Center(child: NovaStar(size: 60))),
            const SizedBox(height: 24),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Column(
                  key: ValueKey(_index),
                  children: [
                    GlassCard(
                      padding: EdgeInsets.zero,
                      radius: 20,
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: Icon(step.icon, size: 30, color: CosmicColors.violet),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.2),
                        children: [
                          TextSpan(text: step.lead),
                          gradientSpan(context, step.accent),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        step.text,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14.5, height: 1.5, color: p.text2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _steps.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: i == _index ? CosmicColors.primaryGradient : null,
                      color: i == _index ? null : CosmicColors.violet.o(.35),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: _index == _steps.length - 1 ? 'Get started' : 'Next',
              icon: Icons.chevron_right_rounded,
              onPressed: _next,
            ),
          ],
        ),
      ),
    );
  }
}
