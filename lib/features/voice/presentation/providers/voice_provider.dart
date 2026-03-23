import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 用包名绝对路径，彻底避免相对路径层级算错
import 'package:ai_assistant/features/voice/data/models/voice_state.dart';
import 'package:ai_assistant/features/voice/data/services/stt_service.dart';
import 'package:ai_assistant/features/voice/data/services/tts_service.dart';
import 'package:ai_assistant/features/chat/data/models/chat_message.dart';
import 'package:ai_assistant/features/chat/data/services/claude_api_service.dart';
import 'package:ai_assistant/core/providers/settings_provider.dart';

class VoiceNotifier extends Notifier<VoiceState> {
  late final SttService _stt;
  late final TtsService _tts;

  static const _ttsEnabledKey = 'tts_enabled';
  static const _ttsRateKey = 'tts_rate';

  @override
  VoiceState build() {
    _stt = SttService();
    _tts = TtsService();
    _loadPreferences();
    _initializeStt();
    return const VoiceState();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      isTtsEnabled: prefs.getBool(_ttsEnabledKey) ?? true,
      ttsRate: prefs.getDouble(_ttsRateKey) ?? 0.5,
    );
  }

  Future<void> _initializeStt() async {
    final ok = await _stt.initialize(
      onError: (error) {
        state = state.copyWith(
          status: VoiceStatus.error,
          errorMessage: '语音识别错误：$error',
        );
      },
    );
    state = state.copyWith(isInitialized: ok);
    if (ok) await _tts.initialize();
  }

  Future<void> startListening() async {
    if (!state.isInitialized) {
      state = state.copyWith(
        status: VoiceStatus.error,
        errorMessage: '语音识别不可用，请检查麦克风权限',
      );
      return;
    }
    if (state.isSpeaking) await _tts.stop();
    state = state.copyWith(
      status: VoiceStatus.listening,
      recognizedText: '',
      assistantReply: '',
      clearError: true,
    );
    await _stt.startListening(
      onResult: (text, isFinal) {
        state = state.copyWith(recognizedText: text);
        if (isFinal && text.trim().isNotEmpty) {
          _onRecognitionDone(text.trim());
        }
      },
      onDone: () {
        if (state.isListening && state.recognizedText.trim().isNotEmpty) {
          _onRecognitionDone(state.recognizedText.trim());
        } else if (state.isListening) {
          state = state.copyWith(status: VoiceStatus.idle);
        }
      },
    );
  }

  Future<void> stopListening() async {
    if (!state.isListening) return;
    await _stt.stopListening();
  }

  Future<void> cancelListening() async {
    await _stt.cancelListening();
    state = state.copyWith(
      status: VoiceStatus.idle,
      recognizedText: '',
      clearError: true,
    );
  }

  Future<void> _onRecognitionDone(String text) async {
    state = state.copyWith(status: VoiceStatus.processing, recognizedText: text);
    final apiService = ref.read(claudeApiServiceProvider);
    final messages = [ChatMessage.user(text)];
    try {
      final stream = apiService.sendMessageStream(
        messages: messages,
        systemPrompt: '你是一个语音助手，回答要简短口语化，不超过100字，不使用Markdown格式。',
        maxTokens: 512,
      );
      String reply = '';
      await for (final chunk in stream) {
        reply += chunk;
        state = state.copyWith(assistantReply: reply);
      }
      if (state.isTtsEnabled && reply.isNotEmpty) {
        await _speakReply(reply);
      } else {
        state = state.copyWith(status: VoiceStatus.idle);
      }
    } on ClaudeApiException catch (e) {
      state = state.copyWith(status: VoiceStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(status: VoiceStatus.error, errorMessage: '发生错误，请重试');
    }
  }

  Future<void> _speakReply(String text) async {
    state = state.copyWith(status: VoiceStatus.speaking);
    await _tts.speak(
      text,
      rate: state.ttsRate,
      onComplete: () => state = state.copyWith(status: VoiceStatus.idle),
      onError: (error) => state = state.copyWith(
        status: VoiceStatus.error,
        errorMessage: '朗读失败：$error',
      ),
    );
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    state = state.copyWith(status: VoiceStatus.idle);
  }

  Future<void> setTtsEnabled(bool enabled) async {
    state = state.copyWith(isTtsEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_ttsEnabledKey, enabled);
    if (!enabled && state.isSpeaking) await _tts.stop();
  }

  Future<void> setTtsRate(double rate) async {
    state = state.copyWith(ttsRate: rate);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_ttsRateKey, rate);
  }

  void clearError() {
    state = state.copyWith(clearError: true, status: VoiceStatus.idle);
  }
}

final voiceProvider = NotifierProvider<VoiceNotifier, VoiceState>(
  VoiceNotifier.new,
);
