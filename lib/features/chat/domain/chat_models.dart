enum ChatRole { user, assistant }

/// streaming = placeholder being generated (never persisted),
/// complete / stopped / error are persisted to Firestore.
enum MessageStatus { complete, streaming, stopped, error }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.status,
    required this.createdAt,
    this.errorText,
  });

  final String id;
  final ChatRole role;
  final String content;
  final MessageStatus status;
  final DateTime createdAt;
  final String? errorText;

  ChatMessage copyWith({String? content, MessageStatus? status, String? errorText}) => ChatMessage(
        id: id,
        role: role,
        content: content ?? this.content,
        status: status ?? this.status,
        createdAt: createdAt,
        errorText: errorText ?? this.errorText,
      );
}

class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.title,
    required this.preview,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String preview;
  final DateTime updatedAt;
}

/// One turn sent to the gateway.
class GatewayMessage {
  const GatewayMessage(this.role, this.content);
  final ChatRole role;
  final String content;

  Map<String, String> toJson() => {
        'role': role == ChatRole.user ? 'user' : 'assistant',
        'content': content,
      };
}
