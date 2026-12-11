import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 5 - Forgot Password. PLACEHOLDER: no email is sent (Phase 3).
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Reset password',
      body: Column(
        children: [
          const SizedBox(height: 150, child: Center(child: NovaStar(size: 42))),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              children: [const TextSpan(text: 'Forgot your '), gradientSpan(context, 'password'), const TextSpan(text: '?')],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              "Enter your email and we'll send you a link to set a new one.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.5, color: p.text2),
            ),
          ),
          const SizedBox(height: 24),
          const CosmicTextField(hint: 'Email address', icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 6),
          GradientButton(
            label: 'Send reset link',
            onPressed: () {
              showComingSoon(context, 'Phase 3');
              context.go(Routes.login);
            },
          ),
          const SizedBox(height: 16),
          TextButton(onPressed: () => context.go(Routes.login), child: const Text('Back to sign in')),
        ],
      ),
    );
  }
}
