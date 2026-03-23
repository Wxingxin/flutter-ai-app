enum VoiceStatus {
  idle,        // 空闲
  listening,   // 正在录音/识别
  processing,  // 识别完成，等待 AI 回复
  speaking,    // TTS 朗读中
  error,       // 出错
}

class VoiceState {
  final VoiceStatus status;
  final String recognizedText;   // STT 识别到的文字（实时）
  final String assistantReply;   // AI 回复（TTS 朗读内容）
  final String? errorMessage;
  final bool isTtsEnabled;       // 是否开启自动朗读
  final double ttsRate;          // 朗读速度 0.1-1.0
  final bool isInitialized;      // STT 插件是否初始化成功

  const VoiceState({
    this.status = VoiceStatus.idle,
    this.recognizedText = '',
    this.assistantReply = '',
    this.errorMessage,
    this.isTtsEnabled = true,
    this.ttsRate = 0.5,
    this.isInitialized = false,
  });

  bool get isListening => status == VoiceStatus.listening;
  bool get isSpeaking => status == VoiceStatus.speaking;
  bool get isProcessing => status == VoiceStatus.processing;
  bool get isBusy => isListening || isSpeaking || isProcessing;

  VoiceState copyWith({
    VoiceStatus? status,
    String? recognizedText,
    String? assistantReply,
    String? errorMessage,
    bool clearError = false,
    bool? isTtsEnabled,
    double? ttsRate,
    bool? isInitialized,
  }) =>
      VoiceState(
        status: status ?? this.status,
        recognizedText: recognizedText ?? this.recognizedText,
        assistantReply: assistantReply ?? this.assistantReply,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        isTtsEnabled: isTtsEnabled ?? this.isTtsEnabled,
        ttsRate: ttsRate ?? this.ttsRate,
        isInitialized: isInitialized ?? this.isInitialized,
      );
}
