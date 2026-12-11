import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/features/auth/presentation/forgot_password_screen.dart';
import 'package:nova_ai/features/auth/presentation/login_screen.dart';
import 'package:nova_ai/features/auth/presentation/onboarding_screen.dart';
import 'package:nova_ai/features/auth/presentation/register_screen.dart';
import 'package:nova_ai/features/auth/presentation/splash_screen.dart';
import 'package:nova_ai/features/chat/presentation/chat_screen.dart';
import 'package:nova_ai/features/document/presentation/document_screen.dart';
import 'package:nova_ai/features/document/presentation/file_manager_screen.dart';
import 'package:nova_ai/features/history/presentation/history_screen.dart';
import 'package:nova_ai/features/history/presentation/search_history_screen.dart';
import 'package:nova_ai/features/home/presentation/home_screen.dart';
import 'package:nova_ai/features/memory/presentation/memory_screen.dart';
import 'package:nova_ai/features/profile/presentation/profile_screen.dart';
import 'package:nova_ai/features/settings/presentation/notifications_screen.dart';
import 'package:nova_ai/features/settings/presentation/privacy_screen.dart';
import 'package:nova_ai/features/settings/presentation/settings_screen.dart';
import 'package:nova_ai/features/settings/presentation/usage_screen.dart';
import 'package:nova_ai/features/subscription/presentation/subscription_screen.dart';
import 'package:nova_ai/features/translator/presentation/translator_screen.dart';
import 'package:nova_ai/features/vision/presentation/vision_screen.dart';
import 'package:nova_ai/features/voice/presentation/voice_screen.dart';
import 'package:nova_ai/features/writing/presentation/writing_screen.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';
import 'routes.dart';

ViewState _state(GoRouterState s) => ViewState.parse(s.uri.queryParameters['state']);

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: Routes.forgot, builder: (_, __) => const ForgotPasswordScreen()),

      // Tab screens share the bottom navigation bar.
      ShellRoute(
        builder: (context, state, child) => _TabShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, __) => const HomeScreen()),
          GoRoute(path: Routes.history, builder: (_, s) => HistoryScreen(state: _state(s))),
          GoRoute(path: Routes.profile, builder: (_, __) => const ProfileScreen()),
        ],
      ),

      GoRoute(
        path: Routes.chat,
        builder: (_, s) => ChatScreen(
          key: ValueKey(s.uri.queryParameters['c'] ?? 'new'),
          conversationId: s.uri.queryParameters['c'],
        ),
      ),
      GoRoute(path: Routes.voice, builder: (_, __) => const VoiceScreen()),
      GoRoute(path: Routes.vision, builder: (_, __) => const VisionScreen()),
      GoRoute(path: Routes.document, builder: (_, __) => const DocumentScreen()),
      GoRoute(path: Routes.translator, builder: (_, __) => const TranslatorScreen()),
      GoRoute(path: Routes.writing, builder: (_, __) => const WritingScreen()),
      GoRoute(path: Routes.memory, builder: (_, __) => const MemoryScreen()),
      GoRoute(path: Routes.searchHistory, builder: (_, s) => SearchHistoryScreen(state: _state(s))),
      GoRoute(path: Routes.files, builder: (_, s) => FileManagerScreen(state: _state(s))),
      GoRoute(path: Routes.settings, builder: (_, __) => const SettingsScreen()),
      GoRoute(path: Routes.subscription, builder: (_, __) => const SubscriptionScreen()),
      GoRoute(path: Routes.usage, builder: (_, __) => const UsageScreen()),
      GoRoute(path: Routes.privacy, builder: (_, __) => const PrivacyScreen()),
      GoRoute(path: Routes.notifications, builder: (_, s) => NotificationsScreen(state: _state(s))),
    ],
  );
});

/// Page content + floating bottom navigation (Home, History, Profile).
class _TabShell extends StatelessWidget {
  const _TabShell({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Material(
            type: MaterialType.transparency,
            child: CosmicNavBar(location: location),
          ),
        ),
      ],
    );
  }
}
