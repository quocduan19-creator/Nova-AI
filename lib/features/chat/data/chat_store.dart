import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:nova_ai/features/chat/domain/chat_models.dart';

/// Persistence for conversations (Firestore in production).
/// Ids are generated synchronously so the UI never waits on the network:
/// Firestore queues writes offline and syncs them later.
abstract class ChatStore {
  String newConversationId(String uid);
  String newMessageId(String uid, String conversationId);

  Future<void> createConversation(String uid, String conversationId, {required String title});

  /// Saves (or overwrites) a message and bumps the conversation preview + updatedAt.
  Future<void> saveMessage(String uid, String conversationId, ChatMessage message, {required String preview});

  Future<void> deleteMessage(String uid, String conversationId, String messageId);

  Future<List<ChatMessage>> loadMessages(String uid, String conversationId);

  Stream<List<ConversationSummary>> watchConversations(String uid);
}

class FirestoreChatStore implements ChatStore {
  FirestoreChatStore([FirebaseFirestore? db]) : _db = db;

  FirebaseFirestore? _db;
  FirebaseFirestore get db => _db ??= FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _convs(String uid) =>
      db.collection('users').doc(uid).collection('conversations');

  CollectionReference<Map<String, dynamic>> _msgs(String uid, String cid) => _convs(uid).doc(cid).collection('messages');

  @override
  String newConversationId(String uid) => _convs(uid).doc().id;

  @override
  String newMessageId(String uid, String conversationId) => _msgs(uid, conversationId).doc().id;

  @override
  Future<void> createConversation(String uid, String conversationId, {required String title}) {
    final now = Timestamp.now();
    return _convs(uid).doc(conversationId).set({
      'title': title,
      'preview': '',
      'createdAt': now,
      'updatedAt': now,
    });
  }

  @override
  Future<void> saveMessage(String uid, String conversationId, ChatMessage m, {required String preview}) {
    final batch = db.batch();
    batch.set(_msgs(uid, conversationId).doc(m.id), {
      'role': m.role == ChatRole.user ? 'user' : 'assistant',
      'content': m.content,
      'status': m.status.name,
      'createdAt': Timestamp.fromDate(m.createdAt),
      if (m.errorText != null) 'errorText': m.errorText,
    });
    batch.update(_convs(uid).doc(conversationId), {
      'preview': preview.length > 200 ? preview.substring(0, 200) : preview,
      'updatedAt': Timestamp.now(),
    });
    return batch.commit();
  }

  @override
  Future<void> deleteMessage(String uid, String conversationId, String messageId) =>
      _msgs(uid, conversationId).doc(messageId).delete();

  @override
  Future<List<ChatMessage>> loadMessages(String uid, String conversationId) async {
    final snap = await _msgs(uid, conversationId).orderBy('createdAt').get();
    final out = <ChatMessage>[];
    for (final d in snap.docs) {
      final data = d.data();
      final status = MessageStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => MessageStatus.complete,
      );
      if (status == MessageStatus.streaming) continue; // never trust a half-written placeholder
      out.add(ChatMessage(
        id: d.id,
        role: data['role'] == 'assistant' ? ChatRole.assistant : ChatRole.user,
        content: (data['content'] as String?) ?? '',
        status: status,
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        errorText: data['errorText'] as String?,
      ));
    }
    return out;
  }

  @override
  Stream<List<ConversationSummary>> watchConversations(String uid) {
    return _convs(uid).orderBy('updatedAt', descending: true).limit(50).snapshots().map(
          (snap) => [
            for (final d in snap.docs)
              ConversationSummary(
                id: d.id,
                title: (d.data()['title'] as String?) ?? 'New chat',
                preview: (d.data()['preview'] as String?) ?? '',
                updatedAt: (d.data()['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              ),
          ],
        );
  }
}
