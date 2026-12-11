import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/theme/theme.dart';
import 'common.dart';
import 'cosmic_background.dart';

/// Standard page frame for ALL screens: shared [CosmicBackground], fixed header
/// (back button, title, actions), content centred at max 600 px for tablets.
///
/// - [scroll] true: [body] is placed in a scroll view.
/// - [scroll] false: [body] fills the remaining space (use for custom layouts).
/// - [hasNavBar]: adds bottom padding so content clears the bottom navigation.
class CosmicScaffold extends StatelessWidget {
  const CosmicScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions = const [],
    this.showBack = true,
    this.kind = CosmicBackgroundKind.standard,
    this.scroll = true,
    this.hasNavBar = false,
    this.bottom,
    this.scrollController,
  });

  final Widget body;
  final String? title;
  final List<Widget> actions;
  final bool showBack;
  final CosmicBackgroundKind kind;
  final bool scroll;
  final bool hasNavBar;
  final Widget? bottom;
  final ScrollController? scrollController;

  static const double maxContentWidth = 600;

  @override
  Widget build(BuildContext context) {
    final p = context.cosmic;
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: p.isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: p.isDark ? Brightness.dark : Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: CosmicBackground(
        kind: kind,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: bottom != null || !hasNavBar,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  children: [
                    if (title != null)
                      _TopBar(title: title!, actions: actions, showBack: showBack),
                    Expanded(
                      child: scroll
                          ? SingleChildScrollView(
                              controller: scrollController,
                              padding: EdgeInsets.fromLTRB(18, 4, 18, hasNavBar ? 110 : 28),
                              child: body,
                            )
                          : body,
                    ),
                    if (bottom != null) bottom!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.actions, required this.showBack});

  final String title;
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      child: Row(
        children: [
          if (showBack) ...[
            CosmicIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Back',
              onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: .2),
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 10), a],
        ],
      ),
    );
  }
}
