import 'dart:async';

import 'package:nova_ai/features/auth/data/auth_service.dart';
import 'package:nova_ai/features/chat/data/chat_store.dart';
import 'package:nova_ai/features/chat/data/gateway_client.dart';
import 'package:nova_ai/features/chat/domain/chat_models.dart';

// TEST DOUBLES ONLY. They live in /test and are never used by the app.

class FakeAuth implements AuthService {
  FakeAuth({this.fail = false});
  final bool fail;

  @override
  Future<String> ensureUid() async {
    if (fail) throw StateError('Firebase is not configured. See backend/SETUP.md (step 3).');
    return 'uid-1';
  }

  @override
  Future<String> idToken() async => 'token-1';
}

class FakeStore implements ChatStore {
  int _n = 0;
  final convs = <String, Map<String, dynamic>>{};
  final msgs = <String, Map<String, ChatMessage>>{}; // convId -> id -> message
  final deleted = <String>[];

  @override
  String newConversationId(String uid) => 'c${++_n}';

  @override
  String newMessageId(String uid, String conversationId) => 'm${++_n}';

  @override
  Future<void> createConversation(String uid, String conversationId, {required String title}) async {
    convs[conversationId] = {'title': title, 'preview': ''};
    msgs[conversationId] = {};
  }

  @override
  Future<void> saveMessage(String uid, String conversationId, ChatMessage message, {required String preview}) async {
    (msgs[conversationId] ??= {})[message.id] = message;
    convs[conversationId]?['preview'] = preview;
  }

  @override
  Future<void> deleteMessage(String uid, String conversationId, String messageId) async {
    msgs[conversationId]?.remove(messageId);
    deleted.add(messageId);
  }

  @override
  Future<List<ChatMessage>> loadMessages(String uid, String conversationId) async {
    final list = (msgs[conversationId] ?? {}).values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  @override
  Stream<List<ConversationSummary>> watchConversations(String uid) => const Stream.empty();
}

/// Gateway double driven by the test: call [emit] / [finish] / [fail] by hand.
class FakeGateway implements ChatGateway {
  final calls = <List<GatewayMessage>>[];
  StreamController<String>? _c;
  bool cancelled = false;

  @override
  Stream<String> streamChat({required List<GatewayMessage> messages, required String idToken}) {
    calls.add(messages);
    cancelled = false;
    _c = StreamController<String>(onCancel: () => cancelled = true);
    return _c!.stream;
  }

  void emit(String text) => _c!.add(text);
  Future<void> finish() => _c!.close();
  void fail(GatewayFailure f) {
    _c!.addError(f);
    _c!.close();
  }
}

/// Lets queued microtasks (async gaps in the controller) run.
Future<void> settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}
