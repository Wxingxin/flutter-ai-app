import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final apiKey = ref.watch(apiKeyProvider);
    final aiModel = ref.watch(aiModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── 外观 ───────────────────────────────────────────────
          _SectionHeader(title: '外观'),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: const Text('主题'),
                trailing: DropdownButton<ThemeMode>(
                  value: themeMode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('跟随系统'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('浅色'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('深色'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── AI 配置 ────────────────────────────────────────────
          _SectionHeader(title: 'AI 配置'),
          _SettingsCard(
            children: [
              // API Key
              ListTile(
                leading: const Icon(Icons.key_outlined),
                title: const Text('API Key'),
                subtitle: Text(
                  apiKey.isEmpty
                      ? '未设置'
                      : '${apiKey.substring(0, 8)}...',
                  style: TextStyle(
                    color: apiKey.isEmpty ? Colors.red : Colors.green,
                    fontSize: 13,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showApiKeyDialog(context, ref, apiKey),
              ),

              const Divider(height: 1, indent: 56),

              // 模型选择
              ListTile(
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('AI 模型'),
                trailing: DropdownButton<String>(
                  value: aiModel,
                  underline: const SizedBox(),
                  items: supportedModels
                      .map((m) => DropdownMenuItem(
                            value: m.$2,
                            child: Text(m.$1,
                                style: const TextStyle(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (model) {
                    if (model != null) {
                      ref.read(aiModelProvider.notifier).setModel(model);
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── 关于 ───────────────────────────────────────────────
          _SectionHeader(title: '关于'),
          _SettingsCard(
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('版本'),
                trailing: Text(
                  '1.0.0',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showApiKeyDialog(
    BuildContext context,
    WidgetRef ref,
    String currentKey,
  ) {
    final controller = TextEditingController(text: currentKey);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('设置 API Key'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'sk-ant-...',
            labelText: 'Anthropic API Key',
          ),
          obscureText: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              ref.read(apiKeyProvider.notifier).save(controller.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(children: children),
    );
  }
}
