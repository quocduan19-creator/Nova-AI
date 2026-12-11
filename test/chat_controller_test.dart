import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/features/chat/application/chat_controller.dart';
import 'package:nova_ai/features/chat/data/gateway_client.dart';
import 'package:nova_ai/features/chat/domain/chat_models.dart';

import 'support/fakes.dart';

// NOTE: written in a workspace without Flutter/Dart, so these have NOT been run yet.
// Run `flutter test` on your machine.

({ProviderContainer c, FakeGateway gw, FakeStore store, ChatController ctrl}) setup({bool authFails = false}) {
  final gw = FakeGateway();
  final store = FakeStore();
  final c = ProviderContainer(overrides: [
    authServiceProvider.overrideWithValue(FakeAuth(fail: authFails)),
    chatStoreProvider.overrideWithValue(store),
    chatGatewayProvider.overrideWithValue(gw),
  ]);
  c.listen(chatControllerProvider, (_, __) {}); // keep the autoDispose provider alive
  return (c: c, gw: gw, store: store, ctrl: c.read(chatControllerProvider.notifier));
}

void main() {
  test('send: streams deltas progressively, then completes and persists both messages', () async {
    final t = setup();
    addTearDown(t.c.dispose);

    expect(await t.ctrl.send('Hello'), isTrue);
    await settle();
    var s = t.c.read(chatControllerProvider);
    expect(s.phase, ChatPhase.thinking);
    expect(s.messages.map((m) => m.role), [ChatRole.user, ChatRole.assistant]);
    expect(s.messages.last.status, MessageStatus.streaming);

    t.gw.emit('Hi ');
    await settle();
    s = t.c.read(chatControllerProvider);
    expect(s.phase, ChatPhase.generating);
    expect(s.messages.last.content, 'Hi ');

    t.gw.emit('there');
    await t.gw.finish();
    await settle();
    s = t.c.read(chatControllerProvider);
    expect(s.phase, ChatPhase.idle);
    expect(s.messages.last.content, 'Hi there');
    expect(s.messages.last.status, MessageStatus.complete);

    final saved = t.store.msgs[s.conversationId]!.values.toList();
    expect(saved.length, 2);
    expect(t.store.convs[s.conversationId]!['title'], 'Hello');
  });

  test('stop: cancels the stream for real and keeps the partial answer', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    await t.ctrl.send('Write a long essay');
    await settle();
    t.gw.emit('Once upon');
    await settle();

    t.ctrl.stop();
    await settle();

    expect(t.gw.cancelled, isTrue, reason: 'closing the stream is what aborts the gateway/Gemini request');
    final s = t.c.read(chatControllerProvider);
    expect(s.phase, ChatPhase.idle);
    expect(s.messages.last.content, 'Once upon');
    expect(s.messages.last.status, MessageStatus.stopped);
    expect(t.store.msgs[s.conversationId]!.values.last.status, MessageStatus.stopped);
  });

  test('stop before any text removes the empty placeholder', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    await t.ctrl.send('Hi');
    await settle();
    t.ctrl.stop();
    await settle();
    final s = t.c.read(chatControllerProvider);
    expect(s.messages.length, 1);
    expect(s.messages.single.role, ChatRole.user);
    expect(s.phase, ChatPhase.idle);
  });

  test('regenerate: replaces the last answer, same context, old answer deleted', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    await t.ctrl.send('Capital of France?');
    await settle();
    t.gw.emit('Paris');
    await t.gw.finish();
    await settle();
    final firstAnswerId = t.c.read(chatControllerProvider).messages.last.id;

    await t.ctrl.regenerate();
    await settle();
    expect(t.gw.calls.length, 2);
    expect(t.gw.calls[1].map((m) => m.content), ['Capital of France?']);
    t.gw.emit('The capital is Paris.');
    await t.gw.finish();
    await settle();

    final s = t.c.read(chatControllerProvider);
    expect(s.messages.length, 2);
    expect(s.messages.last.content, 'The capital is Paris.');
    expect(t.store.deleted, contains(firstAnswerId));
  });

  test('error: shows friendly message, is excluded from context, regenerate recovers', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    await t.ctrl.send('Hello');
    await settle();
    t.gw.fail(GatewayFailure('network', friendlyMessage('network')));
    await settle();

    var s = t.c.read(chatControllerProvider);
    expect(s.phase, ChatPhase.idle);
    expect(s.messages.last.status, MessageStatus.error);
    expect(s.messages.last.errorText, contains('Connection problem'));

    await t.ctrl.regenerate();
    await settle();
    expect(t.gw.calls.last.map((m) => m.content), ['Hello'], reason: 'failed answer must not be sent as context');
    t.gw.emit('Hi!');
    await t.gw.finish();
    await settle();
    s = t.c.read(chatControllerProvider);
    expect(s.messages.last.status, MessageStatus.complete);
  });

  test('open old conversation, then continue with the right context', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    // seed a stored conversation
    await t.store.createConversation('uid-1', 'old', title: 'Trip');
    final base = DateTime(2026, 1, 1);
    await t.store.saveMessage('uid-1', 'old',
        ChatMessage(id: 'a', role: ChatRole.user, content: 'Plan Japan trip', status: MessageStatus.complete, createdAt: base),
        preview: '');
    await t.store.saveMessage('uid-1', 'old',
        ChatMessage(id: 'b', role: ChatRole.assistant, content: 'Go in November.', status: MessageStatus.complete, createdAt: base.add(const Duration(seconds: 1))),
        preview: '');

    await t.ctrl.open('old');
    final opened = t.c.read(chatControllerProvider);
    expect(opened.messages.map((m) => m.content), ['Plan Japan trip', 'Go in November.']);

    await t.ctrl.send('And the weather?');
    await settle();
    expect(t.gw.calls.single.map((m) => '${m.role.name}:${m.content}'), [
      'user:Plan Japan trip',
      'assistant:Go in November.',
      'user:And the weather?',
    ]);
    t.gw.emit('Cool and crisp.');
    await t.gw.finish();
    await settle();
    // saved into the SAME conversation, not a new one
    expect(t.store.msgs['old']!.length, 4);
  });

  test('auth/Firebase failure: send is refused with a notice, nothing is sent', () async {
    final t = setup(authFails: true);
    addTearDown(t.c.dispose);
    expect(await t.ctrl.send('Hello'), isFalse);
    final s = t.c.read(chatControllerProvider);
    expect(s.messages, isEmpty);
    expect(s.notice, contains('Firebase is not configured'));
    expect(t.gw.calls, isEmpty);
  });

  test('cannot send while a reply is being generated', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    await t.ctrl.send('one');
    await settle();
    expect(await t.ctrl.send('two'), isFalse);
    expect(t.gw.calls.length, 1);
  });

  test('new chat stops generation and clears the conversation', () async {
    final t = setup();
    addTearDown(t.c.dispose);
    await t.ctrl.send('one');
    await settle();
    t.gw.emit('partial');
    await settle();
    t.ctrl.newChat();
    await settle();
    expect(t.gw.cancelled, isTrue);
    final s = t.c.read(chatControllerProvider);
    expect(s.messages, isEmpty);
    expect(s.conversationId, isNull);
  });
}
