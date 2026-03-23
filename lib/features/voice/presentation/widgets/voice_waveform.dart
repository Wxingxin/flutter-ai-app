import 'dart:math';
import 'package:flutter/material.dart';

/// 简单的声波动画（录音中显示）
class VoiceWaveform extends StatefulWidget {
  final bool isActive;
  final Color? color;

  const VoiceWaveform({super.key, required this.isActive, this.color});

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _random = Random();
  final List<double> _heights = List.generate(20, (_) => 0.2);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..addListener(_updateHeights);

    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(VoiceWaveform old) {
    super.didUpdateWidget(old);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
      setState(() {
        for (int i = 0; i < _heights.length; i++) {
          _heights[i] = 0.2;
        }
      });
    }
  }

  void _updateHeights() {
    if (!widget.isActive) return;
    setState(() {
      for (int i = 0; i < _heights.length; i++) {
        _heights[i] = 0.2 + _random.nextDouble() * 0.8;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(_heights.length, (i) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            width: 3,
            height: 48 * _heights[i],
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(widget.isActive ? 0.8 : 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}
