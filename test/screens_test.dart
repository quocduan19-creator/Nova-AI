import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/app/app.dart';
import 'package:nova_ai/features/chat/application/chat_controller.dart';
import 'package:nova_ai/routing/app_router.dart';
import 'package:nova_ai/routing/routes.dart';
import 'package:nova_ai/shared/widgets/widgets.dart';

import 'support/fakes.dart';

// NOTE: written in a workspace without Flutter, so these tests have NOT been run.
// Run `flutter test` on your machine.

void main() {
  test('all 22 screens have a route', () {
    expect(Routes.all.length, 22);
    expect(Routes.all.values.toSet().length, 22);
  });

  for (final entry in Routes.all.entries) {
    testWidgets('${entry.key} renders on the cosmic background', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final container = ProviderContainer(overrides: [
        authServiceProvider.overrideWithValue(FakeAuth()),
        chatStoreProvider.overrideWithValue(FakeStore()),
        chatGatewayProvider.overrideWithValue(FakeGateway()),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NovaApp()));
      container.read(routerProvider).go(entry.value);
      // Use pump (not pumpAndSettle): Splash timers and looping animations never settle.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CosmicBackground), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
