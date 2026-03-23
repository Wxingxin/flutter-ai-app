import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../router/app_router.dart';

// Provider 检测是否是第一次启动
final isFirstLaunchProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return !(prefs.getBool('onboarding_done') ?? false);
});

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  Future<void> _finish(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (context.mounted) context.go(AppRoutes.chat);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Spacer(),

              // 图标
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.auto_awesome, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 32),

              Text(
                '欢迎使用私人助手',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                '你的智能 AI 助手，支持对话、语音交互和日程管理',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.55),
                      height: 1.5,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              // 功能列表
              ..._features(colorScheme).map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: f.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(f.icon, color: f.color, size: 22),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f.title,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600)),
                          Text(f.subtitle,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: colorScheme.onSurface.withOpacity(0.5))),
                        ],
                      ),
                    ),
                  ],
                ),
              )),

              const Spacer(),

              // 开始按钮
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _finish(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('开始使用', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '使用前请在设置中配置 Anthropic API Key',
                style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withOpacity(0.4)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_FeatureItem> _features(ColorScheme cs) => [
        _FeatureItem(
          icon: Icons.chat_bubble_rounded,
          color: cs.primary,
          title: 'AI 智能对话',
          subtitle: '流式输出，Markdown 渲染，历史记录持久化',
        ),
        _FeatureItem(
          icon: Icons.mic_rounded,
          color: Colors.deepPurple,
          title: '语音交互',
          subtitle: '语音输入识别，AI 回复自动朗读',
        ),
        _FeatureItem(
          icon: Icons.check_circle_rounded,
          color: Colors.teal,
          title: '日程任务管理',
          subtitle: '设置优先级、截止时间、到期本地通知提醒',
        ),
      ];
}

class _FeatureItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _FeatureItem(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle});
}
