import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';

class SttService {
  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;

  bool get isAvailable => _initialized;

  /// 初始化 STT，返回是否成功
  Future<bool> initialize({
    required void Function(String error) onError,
  }) async {
    _initialized = await _stt.initialize(
      onError: (SpeechRecognitionError error) {
        onError(error.errorMsg);
      },
      debugLogging: false,
    );
    return _initialized;
  }

  /// 开始监听
  /// [onResult] 每次识别到文字都会回调（含中间结果）
  /// [onDone] 识别结束（用户停顿或超时）
  Future<void> startListening({
    required void Function(String text, bool isFinal) onResult,
    required void Function() onDone,
    String localeId = 'zh_CN',
  }) async {
    if (!_initialized) return;

    await _stt.listen(
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3), // 停顿 3 秒自动结束
      partialResults: true,
      localeId: localeId,
      listenMode: ListenMode.confirmation,
    );
  }

  /// 停止监听（用户主动停止）
  Future<void> stopListening() async {
    await _stt.stop();
  }

  /// 取消监听（丢弃结果）
  Future<void> cancelListening() async {
    await _stt.cancel();
  }

  /// 获取设备支持的语言列表
  Future<List<LocaleName>> getLocales() async {
    return _stt.locales();
  }

  bool get isListening => _stt.isListening;
}
