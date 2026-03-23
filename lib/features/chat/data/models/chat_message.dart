import 'package:uuid/uuid.dart';

enum MessageRole { user, assistant }

class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime createdAt;
  final bool isStreaming; // 是否正在流式输出中

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.isStreaming = false,
  });

  factory ChatMessage.user(String content) => ChatMessage(
        id: const Uuid().v4(),
        role: MessageRole.user,
        content: content,
        createdAt: DateTime.now(),
      );

  factory ChatMessage.assistant(String content, {bool isStreaming = false}) =>
      ChatMessage(
        id: const Uuid().v4(),
        role: MessageRole.assistant,
        content: content,
        createdAt: DateTime.now(),
        isStreaming: isStreaming,
      );

  ChatMessage copyWith({String? content, bool? isStreaming}) => ChatMessage(
        id: id,
        role: role,
        content: content ?? this.content,
        createdAt: createdAt,
        isStreaming: isStreaming ?? this.isStreaming,
      );

  // 转换为 Claude API 格式
  Map<String, dynamic> toApiMap() => {
        'role': role == MessageRole.user ? 'user' : 'assistant',
        'content': content,
      };
}
