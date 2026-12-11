import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/constants/brand.dart';
import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

/// Screen 4 - Register. PLACEHOLDER: navigation only (Firebase Auth in Phase 3).
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return CosmicScaffold(
      title: 'Create account',
      body: Column(
        children: [
          const SizedBox(height: 100, child: Center(child: NovaStar(size: 38))),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              children: [const TextSpan(text: 'Join '), gradientSpan(context, 'NOVA AI')],
            ),
          ),
          const SizedBox(height: 8),
          Text(Brand.slogan, style: TextStyle(fontSize: 14, color: p.text2)),
          const SizedBox(height: 22),
          const CosmicTextField(hint: 'Full name', icon: Icons.person_outline_rounded),
          const CosmicTextField(hint: 'Email address', icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
          const CosmicTextField(hint: 'Password (8+ characters)', icon: Icons.lock_outline_rounded, obscure: true),
          const CosmicTextField(hint: 'Confirm password', icon: Icons.lock_outline_rounded, obscure: true),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'By creating an account you agree to the Terms and Privacy Policy.',
              style: TextStyle(fontSize: 12.5, color: p.text3),
            ),
          ),
          const SizedBox(height: 16),
          GradientButton(label: 'Create account', onPressed: () => context.go(Routes.home)),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Already have an account? ', style: TextStyle(color: p.text2)),
              TextButton(onPressed: () => context.go(Routes.login), child: const Text('Sign in')),
            ],
          ),
        ],
      ),
    );
  }
}
