import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_assistant/features/voice/data/models/voice_state.dart';
import 'package:ai_assistant/features/voice/presentation/providers/voice_provider.dart';
import 'package:ai_assistant/features/voice/presentation/widgets/mic_button.dart';
import 'package:ai_assistant/features/voice/presentation/widgets/voice_waveform.dart';
import 'package:ai_assistant/core/providers/settings_provider.dart';
import 'package:ai_assistant/features/settings/presentation/pages/settings_page.dart';

class VoicePage extends ConsumerWidget {
  const VoicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(voiceProvider);
    final notifier = ref.read(voiceProvider.notifier);
    final apiKey = ref.watch(apiKeyProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('语音助手'),
        actions: [
          IconButton(
            icon: Icon(
              state.isTtsEnabled ? Icons.volume_up : Icons.volume_off,
              color: state.isTtsEnabled ? colorScheme.primary : null,
            ),
            tooltip: state.isTtsEnabled ? '关闭朗读' : '开启朗读',
            onPressed: () => notifier.setTtsEnabled(!state.isTtsEnabled),
          ),
        ],
      ),
      body: apiKey.isEmpty
          ? _ApiKeyBanner(
              onGoSettings: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => const SettingsPage(),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _StatusLabel(state: state),
                    const SizedBox(height: 24),
                    Expanded(child: _TextDisplayArea(state: state)),
                    VoiceWaveform(isActive: state.isListening, color: colorScheme.error),
                    const SizedBox(height: 24),
                    MicButton(
                      isListening: state.isListening,
                      isSpeaking: state.isSpeaking,
                      isProcessing: state.isProcessing,
                      isInitialized: state.isInitialized,
                      onTapDown: () => notifier.startListening(),
                      onTapUp: () => notifier.stopListening(),
                      onTapCancel: () => notifier.cancelListening(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _hintText(state),
                      style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withOpacity(0.45)),
                    ),
                    if (state.isSpeaking) ...[
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: notifier.stopSpeaking,
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: const Text('停止朗读'),
                      ),
                    ],
                    if (state.isTtsEnabled && !state.isBusy) ...[
                      const SizedBox(height: 8),
                      _TtsRateSlider(rate: state.ttsRate, onChanged: notifier.setTtsRate),
                    ],
                    if (state.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      _ErrorBanner(message: state.errorMessage!, onDismiss: notifier.clearError),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  String _hintText(VoiceState state) {
    if (!state.isInitialized) return '正在初始化语音识别...';
    if (state.isListening) return '松开停止录音';
    if (state.isProcessing) return 'AI 思考中...';
    if (state.isSpeaking) return '正在朗读回复...';
    return '点击开始说话';
  }
}

class _StatusLabel extends StatelessWidget {
  final VoiceState state;
  const _StatusLabel({required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    String label; Color color; IconData icon;
    if (state.isListening) { label = '正在聆听...'; color = colorScheme.error; icon = Icons.fiber_manual_record; }
    else if (state.isProcessing) { label = 'AI 处理中'; color = colorScheme.primary; icon = Icons.psychology_outlined; }
    else if (state.isSpeaking) { label = '正在朗读'; color = colorScheme.secondary; icon = Icons.volume_up_rounded; }
    else { label = '准备就绪'; color = colorScheme.onSurface.withOpacity(0.4); icon = Icons.mic_none_rounded; }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }
}

class _TextDisplayArea extends StatelessWidget {
  final VoiceState state;
  const _TextDisplayArea({required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasContent = state.recognizedText.isNotEmpty || state.assistantReply.isNotEmpty;

    if (!hasContent) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.record_voice_over_outlined, size: 48, color: colorScheme.onSurface.withOpacity(0.15)),
            const SizedBox(height: 12),
            Text('对话内容将显示在这里', style: TextStyle(color: colorScheme.onSurface.withOpacity(0.3), fontSize: 14)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.recognizedText.isNotEmpty) ...[
            Row(children: [
              Icon(Icons.person_outline, size: 14, color: colorScheme.onSurface.withOpacity(0.5)),
              const SizedBox(width: 4),
              Text('你说', style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withOpacity(0.5))),
            ]),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
              child: Text(state.recognizedText, style: TextStyle(fontSize: 16, color: colorScheme.onSurface, height: 1.5)),
            ),
          ],
          if (state.assistantReply.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(children: [
              Icon(Icons.auto_awesome, size: 14, color: colorScheme.primary),
              const SizedBox(width: 4),
              Text('AI 回复', style: TextStyle(fontSize: 12, color: colorScheme.primary, fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
              child: Text(state.assistantReply, style: TextStyle(fontSize: 16, color: colorScheme.onSurface, height: 1.6)),
            ),
          ],
        ],
      ),
    );
  }
}

class _TtsRateSlider extends StatelessWidget {
  final double rate;
  final ValueChanged<double> onChanged;
  const _TtsRateSlider({required this.rate, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.slow_motion_video, size: 16),
        Expanded(child: Slider(value: rate, min: 0.2, max: 0.9, divisions: 7, onChanged: onChanged)),
        const Icon(Icons.fast_forward, size: 16),
        const SizedBox(width: 4),
        Text('语速', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;
  const _ErrorBanner({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: colorScheme.errorContainer, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 16, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: TextStyle(fontSize: 13, color: colorScheme.onErrorContainer))),
          GestureDetector(onTap: onDismiss, child: Icon(Icons.close, size: 16, color: colorScheme.onErrorContainer)),
        ],
      ),
    );
  }
}

class _ApiKeyBanner extends StatelessWidget {
  final VoidCallback onGoSettings;
  const _ApiKeyBanner({required this.onGoSettings});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.key_off_outlined, size: 56, color: colorScheme.onSurface.withOpacity(0.3)),
            const SizedBox(height: 16),
            const Text('请先设置 API Key', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            FilledButton(onPressed: onGoSettings, child: const Text('去设置')),
          ],
        ),
      ),
    );
  }
}
