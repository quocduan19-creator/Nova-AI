import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nova_ai/features/auth/data/auth_service.dart';
import 'package:nova_ai/features/chat/data/chat_store.dart';
import 'package:nova_ai/features/chat/data/gateway_client.dart';
import 'package:nova_ai/features/chat/domain/chat_models.dart';
import 'package:nova_ai/providers/firebase_provider.dart';

// ---- dependencies (overridden with in-memory doubles in tests) ----

final authServiceProvider = Provider<AuthService>(
  (ref) => FirebaseAuthService(initError: ref.watch(firebaseInitErrorProvider)),
);
final chatStoreProvider = Provider<ChatStore>((ref) => FirestoreChatStore());
final chatGatewayProvider = Provider<ChatGateway>((ref) => HttpChatGateway());

/// Conversations of the signed-in user, newest first (feeds Chat History).
final conversationsProvider = StreamProvider.autoDispose<List<ConversationSummary>>((ref) async* {
  final uid = await ref.watch(authServiceProvider).ensureUid();
  yield* ref.watch(chatStoreProvider).watchConversations(uid);
});

// ---- state ----

/// idle -> thinking (request sent, no text yet) -> generating (text arriving) -> idle
enum ChatPhase { idle, thinking, generating }

class ChatState {
  const ChatState({
    this.conversationId,
    this.messages = const [],
    this.phase = ChatPhase.idle,
    this.loadingConversation = false,
    this.openError,
    this.notice,
  });

  final String? conversationId;
  final List<ChatMessage> messages;
  final ChatPhase phase;

  /// True while an older conversation is being loaded from Firestore.
  final bool loadingConversation;
  final String? openError;

  /// One-shot message for a snackbar (e.g. "could not save"). Cleared by the screen.
  final String? notice;

  bool get busy => phase != ChatPhase.idle;

  ChatState copyWith({
    String? conversationId,
    List<ChatMessage>? messages,
    ChatPhase? phase,
    bool? loadingConversation,
    Object? openError = _keep,
    Object? notice = _keep,
  }) =>
      ChatState(
        conversationId: conversationId ?? this.conversationId,
        messages: messages ?? this.messages,
        phase: phase ?? this.phase,
        loadingConversation: loadingConversation ?? this.loadingConversation,
        openError: identical(openError, _keep) ? this.openError : openError as String?,
        notice: identical(notice, _keep) ? this.notice : notice as String?,
      );
}

const Object _keep = Object();

const int _maxHistoryMessages = 40;
const int _maxMessageChars = 16000; // must match the gateway limit

final chatControllerProvider = NotifierProvider.autoDispose<ChatController, ChatState>(ChatController.new);

class ChatController extends AutoDisposeNotifier<ChatState> {
  StreamSubscription<String>? _sub;
  String? _uid;
  int _gen = 0; // bumps on every start/stop so late async results are ignored
  bool _starting = false;
  bool _disposed = false;

  @override
  ChatState build() {
    ref.onDispose(() {
      _disposed = true;
      _gen++;
      _sub?.cancel(); // leaving the screen stops generation and closes the connection
      _sub = null;
    });
    return const ChatState();
  }

  // ---------------------------------------------------------------- send

  /// Returns true when the message was accepted (the input box can be cleared).
  Future<bool> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.busy || _starting || state.loadingConversation) return false;
    _starting = true;
    try {
      final uid = await _ensureUid();
      if (uid == null || _disposed) return false;

      final store = ref.read(chatStoreProvider);
      var cid = state.conversationId;
      if (cid == null) {
        cid = store.newConversationId(uid);
        _persist(store.createConversation(uid, cid, title: _title(text)));
      }

      final now = DateTime.now();
      final userMsg = ChatMessage(
        id: store.newMessageId(uid, cid),
        role: ChatRole.user,
        content: text,
        status: MessageStatus.complete,
        createdAt: now,
      );
      final placeholder = ChatMessage(
        id: store.newMessageId(uid, cid),
        role: ChatRole.assistant,
        content: '',
        status: MessageStatus.streaming,
        createdAt: now.add(const Duration(milliseconds: 1)),
      );
      state = state.copyWith(
        conversationId: cid,
        messages: [...state.messages, userMsg, placeholder],
        phase: ChatPhase.thinking,
      );
      _persist(store.saveMessage(uid, cid, userMsg, preview: text));
      unawaited(_generate());
      return true;
    } finally {
      _starting = false;
    }
  }

  // ---------------------------------------------------------------- stop

  /// Real stop: cancels the HTTP stream; the gateway then aborts the Gemini request.
  void stop() {
    if (!state.busy) return;
    _gen++;
    _sub?.cancel();
    _sub = null;
    _finishPlaceholder(stopped: true);
  }

  // ---------------------------------------------------------------- regenerate

  Future<void> regenerate() async {
    if (state.busy || _starting || state.messages.isEmpty) return;
    final last = state.messages.last;
    if (last.role != ChatRole.assistant) return;
    final uid = _uid ?? await _ensureUid();
    final cid = state.conversationId;
    if (uid == null || cid == null || _disposed) return;

    final store = ref.read(chatStoreProvider);
    final remaining = state.messages.sublist(0, state.messages.length - 1);
    final placeholder = ChatMessage(
      id: store.newMessageId(uid, cid),
      role: ChatRole.assistant,
      content: '',
      status: MessageStatus.streaming,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(messages: [...remaining, placeholder], phase: ChatPhase.thinking);
    _persist(store.deleteMessage(uid, cid, last.id));
    unawaited(_generate());
  }

  // ---------------------------------------------------------------- new / open

  void newChat() {
    stop();
    state = const ChatState();
  }

  Future<void> open(String conversationId) async {
    stop();
    state = ChatState(conversationId: conversationId, loadingConversation: true);
    try {
      final uid = await _ensureUid(notify: false);
      if (uid == null) throw StateError('not signed in');
      final msgs = await ref.read(chatStoreProvider).loadMessages(uid, conversationId);
      if (_disposed) return;
      state = ChatState(conversationId: conversationId, messages: msgs);
    } catch (e) {
      debugPrint('open conversation failed: $e');
      if (_disposed) return;
      state = ChatState(
        conversationId: conversationId,
        openError: 'Could not load this conversation. Check your connection and try again.',
      );
    }
  }

  void clearNotice() {
    if (!_disposed && state.notice != null) state = state.copyWith(notice: null);
  }

  // ---------------------------------------------------------------- internals

  /// Starts a generation for the current messages (last one must be the streaming placeholder).
  Future<void> _generate() async {
    final gen = ++_gen;
    final history = _buildHistory();
    String token;
    try {
      token = await ref.read(authServiceProvider).idToken();
    } catch (e) {
      if (gen == _gen && !_disposed) _fail(_authMessage(e));
      return;
    }
    if (gen != _gen || _disposed) return; // user pressed Stop meanwhile

    _sub = ref
        .read(chatGatewayProvider)
        .streamChat(messages: history, idToken: token)
        .listen(
          (delta) => _onDelta(gen, delta),
          onError: (Object e) {
            if (gen != _gen || _disposed) return;
            _fail(e is GatewayFailure ? e.message : friendlyMessage('network'));
          },
          onDone: () {
            if (gen != _gen || _disposed) return;
            _complete();
          },
          cancelOnError: true,
        );
  }

  void _onDelta(int gen, String delta) {
    if (gen != _gen || _disposed || state.messages.isEmpty) return;
    final msgs = [...state.messages];
    final last = msgs.last;
    msgs[msgs.length - 1] = last.copyWith(content: last.content + delta);
    state = state.copyWith(messages: msgs, phase: ChatPhase.generating);
  }

  void _complete() {
    _sub = null;
    _setLast(MessageStatus.complete);
  }

  void _fail(String message) {
    _sub?.cancel();
    _sub = null;
    _setLast(MessageStatus.error, errorText: message);
  }

  void _finishPlaceholder({required bool stopped}) {
    final last = state.messages.isEmpty ? null : state.messages.last;
    if (last == null || last.status != MessageStatus.streaming) {
      state = state.copyWith(phase: ChatPhase.idle);
      return;
    }
    if (stopped && last.content.isEmpty) {
      // Stopped before any text arrived: nothing worth keeping.
      state = state.copyWith(
        messages: state.messages.sublist(0, state.messages.length - 1),
        phase: ChatPhase.idle,
      );
      return;
    }
    _setLast(MessageStatus.stopped);
  }

  void _setLast(MessageStatus status, {String? errorText}) {
    if (state.messages.isEmpty) return;
    final msgs = [...state.messages];
    final done = msgs.last.copyWith(status: status, errorText: errorText);
    msgs[msgs.length - 1] = done;
    state = state.copyWith(messages: msgs, phase: ChatPhase.idle);

    final uid = _uid;
    final cid = state.conversationId;
    if (uid != null && cid != null) {
      final preview = done.content.isNotEmpty ? done.content : (errorText ?? '');
      _persist(ref.read(chatStoreProvider).saveMessage(uid, cid, done, preview: preview));
    }
  }

  /// Context sent to Gemini: only finished turns, merged so roles alternate,
  /// first turn from the user, bounded in size. This is what makes a re-opened
  /// conversation continue with the right context.
  List<GatewayMessage> _buildHistory() {
    final usable = state.messages
        .where((m) => (m.status == MessageStatus.complete || m.status == MessageStatus.stopped) && m.content.trim().isNotEmpty)
        .toList();
    final window = usable.length > _maxHistoryMessages ? usable.sublist(usable.length - _maxHistoryMessages) : usable;

    final out = <GatewayMessage>[];
    for (final m in window) {
      if (out.isEmpty && m.role == ChatRole.assistant) continue;
      if (out.isNotEmpty && out.last.role == m.role) {
        out[out.length - 1] = GatewayMessage(m.role, '${out.last.content}\n\n${m.content}');
      } else {
        out.add(GatewayMessage(m.role, m.content));
      }
    }
    return [
      for (final m in out)
        GatewayMessage(m.role, m.content.length > _maxMessageChars ? m.content.substring(0, _maxMessageChars) : m.content),
    ];
  }

  Future<String?> _ensureUid({bool notify = true}) async {
    try {
      return _uid ??= await ref.read(authServiceProvider).ensureUid();
    } catch (e) {
      debugPrint('auth failed: $e');
      if (notify && !_disposed) state = state.copyWith(notice: _authMessage(e));
      return null;
    }
  }

  String _authMessage(Object e) {
    if (e is StateError) return e.message;
    return 'Could not sign in to NOVA. Check your connection and that Anonymous sign-in is enabled (backend/SETUP.md).';
  }

  /// Fire-and-forget Firestore write. Offline writes queue and sync later, so the UI
  /// never blocks; real failures (e.g. rules) are surfaced once as a notice.
  void _persist(Future<void> write) {
    write.catchError((Object e) {
      debugPrint('firestore write failed: $e');
      if (!_disposed) state = state.copyWith(notice: 'Could not save this conversation to the cloud.');
    });
  }

  String _title(String text) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.length > 40 ? '${t.substring(0, 40)}…' : t;
  }
}
