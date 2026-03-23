import 'package:flutter/material.dart';

class MicButton extends StatefulWidget {
  final bool isListening;
  final bool isSpeaking;
  final bool isProcessing;
  final bool isInitialized;
  final VoidCallback onTapDown;
  final VoidCallback onTapUp;
  final VoidCallback onTapCancel;

  const MicButton({
    super.key,
    required this.isListening,
    required this.isSpeaking,
    required this.isProcessing,
    required this.isInitialized,
    required this.onTapDown,
    required this.onTapUp,
    required this.onTapCancel,
  });

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isActive = widget.isListening;

    return GestureDetector(
      onTapDown: widget.isInitialized && !widget.isSpeaking && !widget.isProcessing
          ? (_) => widget.onTapDown()
          : null,
      onTapUp: widget.isListening ? (_) => widget.onTapUp() : null,
      onTapCancel: widget.isListening ? widget.onTapCancel : null,
      child: SizedBox(
        width: 160,
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 外圈脉冲（录音中）
            if (isActive)
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => Transform.scale(
                  scale: _pulseAnim.value,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary.withOpacity(0.1),
                    ),
                  ),
                ),
              ),

            // 中圈
            if (isActive)
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => Transform.scale(
                  scale: (_pulseAnim.value - 1) * 0.5 + 1.0,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary.withOpacity(0.15),
                    ),
                  ),
                ),
              ),

            // 主按钮
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isActive ? 90 : 80,
              height: isActive ? 90 : 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _buttonColor(context),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: colorScheme.primary.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
              child: _buildIcon(context),
            ),
          ],
        ),
      ),
    );
  }

  Color _buttonColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (!widget.isInitialized) return colorScheme.surfaceContainerHighest;
    if (widget.isListening) return colorScheme.error;
    if (widget.isSpeaking) return colorScheme.secondary;
    if (widget.isProcessing) return colorScheme.surfaceContainerHighest;
    return colorScheme.primary;
  }

  Widget _buildIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.isProcessing) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: colorScheme.primary,
        ),
      );
    }

    if (widget.isSpeaking) {
      return const Icon(Icons.volume_up_rounded, size: 32, color: Colors.white);
    }

    if (widget.isListening) {
      return const Icon(Icons.stop_rounded, size: 32, color: Colors.white);
    }

    return Icon(
      Icons.mic_rounded,
      size: 32,
      color: widget.isInitialized ? Colors.white : colorScheme.onSurface.withOpacity(0.4),
    );
  }
}
