import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_message.dart';
import '../../../../core/providers/settings_provider.dart';

class ClaudeApiException implements Exception {
  final String message;
  final int? statusCode;
  ClaudeApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ClaudeApiException($statusCode): $message';
}

class ClaudeApiService {
  final Dio _dio;
  final String apiKey;
  final String model;

  static const String _webProxyBase = '';
  static const _directBase = 'https://api.anthropic.com';
  static const _apiVersion = '2023-06-01';

  String get _baseUrl {
    if (kIsWeb && _webProxyBase.isNotEmpty) return _webProxyBase;
    return _directBase;
  }

  ClaudeApiService({required this.apiKey, required this.model})
      : _dio = Dio(BaseOptions(
          receiveTimeout: const Duration(minutes: 3),
          sendTimeout: const Duration(seconds: 30),
        ));

  Stream<String> sendMessageStream({
    required List<ChatMessage> messages,
    String? systemPrompt,
    int maxTokens = 2048,
  }) async* {
    if (apiKey.isEmpty) {
      throw ClaudeApiException('API Key 未设置，请前往设置页面配置');
    }

    final headers = {
      'x-api-key': apiKey,
      'anthropic-version': _apiVersion,
      'content-type': 'application/json',
    };

    final body = {
      'model': model,
      'max_tokens': maxTokens,
      'stream': true,
      'messages': messages.map((m) => m.toApiMap()).toList(),
      if (systemPrompt != null) 'system': systemPrompt,
    };

    try {
      final response = await _dio.post<ResponseBody>(
        '$_baseUrl/v1/messages',
        data: jsonEncode(body),
        options: Options(headers: headers, responseType: ResponseType.stream),
      );

      // ✅ 修复：Web 平台 stream 是 Stream<Uint8List>，
      // 先转 bytes → String，再按行解析 SSE
      final StringBuffer lineBuffer = StringBuffer();

      await for (final chunk in response.data!.stream) {
        // chunk 是 Uint8List，用 utf8.decode 转字符串
        final text = utf8.decode(chunk, allowMalformed: true);
        lineBuffer.write(text);

        // 按换行切割，处理完整的 SSE 行
        final raw = lineBuffer.toString();
        final lines = raw.split('\n');

        // 最后一个可能不完整，保留到下次
        lineBuffer.clear();
        lineBuffer.write(lines.last);

        for (int i = 0; i < lines.length - 1; i++) {
          final line = lines[i].trim();
          if (!line.startsWith('data: ')) continue;
          final data = line.substring(6).trim();
          if (data == '[DONE]') return;

          try {
            final json = jsonDecode(data) as Map<String, dynamic>;
            final type = json['type'] as String?;

            if (type == 'content_block_delta') {
              final delta = json['delta'] as Map<String, dynamic>?;
              final t = delta?['text'] as String?;
              if (t != null && t.isNotEmpty) yield t;
            }

            if (type == 'error') {
              final error = json['error'] as Map<String, dynamic>?;
              throw ClaudeApiException(error?['message'] as String? ?? '未知错误');
            }
          } catch (e) {
            if (e is ClaudeApiException) rethrow;
            // JSON 解析失败时跳过该行
          }
        }
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final code = e.response!.statusCode;
        throw ClaudeApiException(
          switch (code) {
            401 => 'API Key 无效或已过期，请重新设置',
            429 => '请求频率超限，请稍后再试',
            529 => 'Anthropic 服务暂时过载，请稍后再试',
            _ => '网络错误 ($code)',
          },
          statusCode: code,
        );
      }
      if (kIsWeb) {
        throw ClaudeApiException('Web 端需要代理服务器，请参考 README 中的代理部署说明。');
      }
      throw ClaudeApiException('网络连接失败：${e.message}');
    }
  }
}

final claudeApiServiceProvider = Provider<ClaudeApiService>((ref) {
  final apiKey = ref.watch(apiKeyProvider);
  final model = ref.watch(aiModelProvider);
  return ClaudeApiService(apiKey: apiKey, model: model);
});
