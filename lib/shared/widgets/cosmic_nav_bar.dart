import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';

/// Bottom navigation: Home, Chat, Voice (glowing centre), History, Profile.
/// Home/History/Profile are tabs (`go`); Chat and Voice are full-screen (`push`).
class CosmicNavBar extends StatelessWidget {
  const CosmicNavBar({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.navBg,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Item(icon: Icons.home_rounded, label: 'Home', active: location.startsWith(Routes.home), onTap: () => context.go(Routes.home)),
                      _Item(icon: Icons.chat_bubble_outline_rounded, label: 'Chat', active: false, onTap: () => context.push(Routes.chat)),
                      const _VoiceOrb(),
                      _Item(icon: Icons.history_rounded, label: 'History', active: location.startsWith(Routes.history), onTap: () => context.go(Routes.history)),
                      _Item(icon: Icons.person_outline_rounded, label: 'Profile', active: location.startsWith(Routes.profile), onTap: () => context.go(Routes.profile)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.active, required this.onTap});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final color = active ? p.text : p.text3;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 58,
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 23, color: active ? CosmicColors.violet : color),
              const SizedBox(height: 3),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceOrb extends StatelessWidget {
  const _VoiceOrb();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Voice',
      child: GestureDetector(
        onTap: () => context.push(Routes.voice),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(-.3, -.4),
              colors: [Color(0xFFB9A8FF), CosmicColors.primary, Color(0xFF3A2A9C)],
              stops: [0, .55, 1],
            ),
            boxShadow: [
              BoxShadow(color: CosmicColors.primary.o(.8), blurRadius: 24),
              BoxShadow(color: CosmicColors.violet.o(.18), spreadRadius: 4),
            ],
          ),
          child: const Icon(Icons.mic_rounded, size: 26, color: Colors.white),
        ),
      ),
    );
  }
}
