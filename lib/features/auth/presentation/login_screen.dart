import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 3 - Login.
/// PLACEHOLDER: the buttons only navigate. Real Firebase Authentication arrives
/// in Phase 3 (no credentials are checked or stored here).
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      body: Column(
        children: [
          const SizedBox(height: 150, child: Center(child: NovaStar(size: 46))),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              children: [const TextSpan(text: 'Welcome '), gradientSpan(context, 'back')],
            ),
          ),
          const SizedBox(height: 8),
          Text('Sign in to continue to NOVA AI', style: TextStyle(fontSize: 14, color: p.text2)),
          const SizedBox(height: 26),
          const CosmicTextField(hint: 'Email address', icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
          const CosmicTextField(hint: 'Password', icon: Icons.lock_outline_rounded, obscure: true),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: () => context.push(Routes.forgot), child: const Text('Forgot password?')),
          ),
          const SizedBox(height: 6),
          GradientButton(label: 'Sign in', onPressed: () => context.go(Routes.home)),
          const SizedBox(height: 16),
          Text('or continue with', style: TextStyle(fontSize: 13, color: p.text3)),
          const SizedBox(height: 16),
          GradientButton(
            label: 'Continue with Google',
            icon: Icons.language_rounded,
            style: GradientButtonStyle.ghost,
            onPressed: () => showComingSoon(context, 'Phase 3'),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('New to NOVA? ', style: TextStyle(color: p.text2)),
              TextButton(onPressed: () => context.push(Routes.register), child: const Text('Create account')),
            ],
          ),
        ],
      ),
    );
  }
}
