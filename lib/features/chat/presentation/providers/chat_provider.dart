import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/chat_message.dart';
import '../../data/services/claude_api_service.dart';
import '../../data/repositories/chat_repository.dart';

// 系统提示词，决定助手的性格与能力
const _systemPrompt = '''
你是一个聪明、友好的私人助手。
- 用简洁、自然的中文回答
- 对于日程和任务相关的问题，可以帮用户规划和提醒
- 回答要简明扼要，除非用户要求详细解释
- 如果不确定，直接说不知道，不要编造信息
''';

// 聊天状态
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? errorMessage;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) =>
      ChatState(
        messages: messages ?? this.messages,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

class ChatNotifier extends Notifier<ChatState> {
  @override
  ChatState build() {
    // 启动时从 Hive 加载历史消息
    final messages = ref.read(chatRepositoryProvider).loadMessages();
    return ChatState(messages: messages);
  }

  Future<void> sendMessage(String userText) async {
    if (userText.trim().isEmpty) return;

    final repo = ref.read(chatRepositoryProvider);
    final apiService = ref.read(claudeApiServiceProvider);

    // 1. 添加用户消息
    final userMsg = ChatMessage.user(userText.trim());
    final messagesWithUser = [...state.messages, userMsg];

    // 2. 添加一条空的 assistant 消息（流式占位）
    final assistantMsg = ChatMessage.assistant('', isStreaming: true);
    state = state.copyWith(
      messages: [...messagesWithUser, assistantMsg],
      isLoading: true,
      clearError: true,
    );

    // 3. 流式接收回复
    try {
      final stream = apiService.sendMessageStream(
        messages: messagesWithUser,
        systemPrompt: _systemPrompt,
      );

      String accumulated = '';

      await for (final chunk in stream) {
        accumulated += chunk;

        // 实时更新最后一条消息的内容
        final updatedMessages = List<ChatMessage>.from(state.messages);
        updatedMessages[updatedMessages.length - 1] =
            assistantMsg.copyWith(content: accumulated, isStreaming: true);

        state = state.copyWith(messages: updatedMessages);
      }

      // 4. 流式结束，标记为非 streaming
      final finalMessages = List<ChatMessage>.from(state.messages);
      finalMessages[finalMessages.length - 1] =
          assistantMsg.copyWith(content: accumulated, isStreaming: false);

      state = state.copyWith(
        messages: finalMessages,
        isLoading: false,
      );

      // 5. 持久化到 Hive
      await repo.saveMessages(finalMessages);
    } on ClaudeApiException catch (e) {
      // 移除空的 assistant 占位消息
      final messagesWithoutPlaceholder = state.messages
          .where((m) => m.id != assistantMsg.id)
          .toList();

      state = state.copyWith(
        messages: messagesWithoutPlaceholder,
        isLoading: false,
        errorMessage: e.message,
      );
    } catch (e) {
      final messagesWithoutPlaceholder = state.messages
          .where((m) => m.id != assistantMsg.id)
          .toList();

      state = state.copyWith(
        messages: messagesWithoutPlaceholder,
        isLoading: false,
        errorMessage: '发生未知错误，请重试',
      );
    }
  }

  void clearHistory() {
    ref.read(chatRepositoryProvider).clearMessages();
    state = const ChatState();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);
