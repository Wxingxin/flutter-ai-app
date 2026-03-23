import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_message.dart';

class ChatRepository {
  final Box _box;
  static const _messagesKey = 'messages';

  ChatRepository(this._box);

  // 加载所有历史消息
  List<ChatMessage> loadMessages() {
    final raw = _box.get(_messagesKey);
    if (raw == null) return [];

    try {
      final list = jsonDecode(raw as String) as List;
      return list.map((item) => _fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  // 保存消息列表（全量覆盖）
  Future<void> saveMessages(List<ChatMessage> messages) async {
    final json = messages.map(_toJson).toList();
    await _box.put(_messagesKey, jsonEncode(json));
  }

  // 清空历史
  Future<void> clearMessages() async {
    await _box.delete(_messagesKey);
  }

  Map<String, dynamic> _toJson(ChatMessage m) => {
        'id': m.id,
        'role': m.role.name,
        'content': m.content,
        'createdAt': m.createdAt.toIso8601String(),
      };

  ChatMessage _fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        role: json['role'] == 'user' ? MessageRole.user : MessageRole.assistant,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(Hive.box('chat_history'));
});
