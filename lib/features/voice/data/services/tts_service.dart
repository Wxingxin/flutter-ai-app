import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // 设置中文语言
    await _tts.setLanguage('zh-CN');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    // iOS 特定配置：允许在静音模式下播放
    if (!kIsWeb) {
      await _tts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
      );
    }

    _initialized = true;
  }

  /// 朗读文本
  /// [onStart] 开始朗读
  /// [onComplete] 朗读完成
  Future<void> speak(
    String text, {
    double rate = 0.5,
    void Function()? onStart,
    void Function()? onComplete,
    void Function(String error)? onError,
  }) async {
    if (!_initialized) await initialize();

    await _tts.setSpeechRate(rate.clamp(0.1, 1.0));

    _tts.setStartHandler(() => onStart?.call());
    _tts.setCompletionHandler(() => onComplete?.call());
    _tts.setErrorHandler((msg) => onError?.call(msg.toString()));

    // 清理 Markdown 符号，避免朗读出 ** # ` 等
    final cleanText = _stripMarkdown(text);
    await _tts.speak(cleanText);
  }

  /// 停止朗读
  Future<void> stop() async {
    await _tts.stop();
  }

  /// 暂停朗读
  Future<void> pause() async {
    await _tts.pause();
  }

  /// 设置语速
  Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate.clamp(0.1, 1.0));
  }

  /// 获取可用语音列表
  Future<dynamic> getVoices() async {
    return _tts.getVoices;
  }

  /// 简单清理 Markdown 格式符号
  String _stripMarkdown(String text) {
    return text
        .replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'$1') // bold
        .replaceAll(RegExp(r'\*(.+?)\*'), r'$1')     // italic
        .replaceAll(RegExp(r'`(.+?)`'), r'$1')        // inline code
        .replaceAll(RegExp(r'#{1,6}\s'), '')           // headers
        .replaceAll(RegExp(r'```[\s\S]*?```'), '（代码块）') // code blocks
        .replaceAll(RegExp(r'\[(.+?)\]\(.+?\)'), r'$1') // links
        .replaceAll(RegExp(r'^\s*[-*]\s', multiLine: true), '') // lists
        .trim();
  }
}
