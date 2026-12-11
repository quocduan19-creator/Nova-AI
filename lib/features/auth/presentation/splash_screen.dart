import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/constants/brand.dart';
import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';
import 'package:nova_ai/shared/theme/theme.dart';

/// Screen 1 - Splash: large glowing Nova star (drawn by the hero background),
/// NOVA AI wordmark and slogan. Moves on automatically or on tap.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2400), _next);
  }

  void _next() {
    if (mounted) context.go(Routes.onboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: p.isDark
          ? const [Colors.white, CosmicColors.violet]
          : const [Color(0xFF3A2A9C), CosmicColors.primary],
    );

    return CosmicScaffold(
      kind: CosmicBackgroundKind.hero,
      scroll: false,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _next,
        child: Align(
          alignment: const Alignment(0, 0.3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (rect) => gradient.createShader(rect),
                child: const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'NOVA ', style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: 'AI', style: TextStyle(fontWeight: FontWeight.w300)),
                    ],
                  ),
                  style: TextStyle(fontSize: 40, letterSpacing: 10, color: Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              Text(Brand.slogan, style: TextStyle(fontSize: 15, letterSpacing: .6, color: p.text2)),
              const SizedBox(height: 44),
              SizedBox(
                width: 150,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: CosmicColors.violet.o(.22),
                    valueColor: const AlwaysStoppedAnimation(CosmicColors.blue),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
