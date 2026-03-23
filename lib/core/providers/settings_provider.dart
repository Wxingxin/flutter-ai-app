import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── 主题模式 Provider ──────────────────────────────────────────

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    _loadTheme();
    return ThemeMode.system;
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key) ?? 'system';
    state = _fromString(value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _toString(mode));
  }

  String _toString(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        _ => 'system',
      };

  ThemeMode _fromString(String value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// ── API Key Provider ───────────────────────────────────────────

class ApiKeyNotifier extends Notifier<String> {
  static const _key = 'api_key';

  @override
  String build() {
    _load();
    return '';
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(_key) ?? '';
  }

  Future<void> save(String key) async {
    state = key;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, key);
  }

  Future<void> clear() async {
    state = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final apiKeyProvider = NotifierProvider<ApiKeyNotifier, String>(
  ApiKeyNotifier.new,
);

// ── AI 模型选择 Provider ───────────────────────────────────────

class AiModelNotifier extends Notifier<String> {
  static const _key = 'ai_model';
  static const defaultModel = 'claude-3-5-sonnet-20241022';

  @override
  String build() {
    _load();
    return defaultModel;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(_key) ?? defaultModel;
  }

  Future<void> setModel(String model) async {
    state = model;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, model);
  }
}

final aiModelProvider = NotifierProvider<AiModelNotifier, String>(
  AiModelNotifier.new,
);

// 支持的模型列表
const supportedModels = [
  ('Claude 3.5 Sonnet', 'claude-3-5-sonnet-20241022'),
  ('Claude 3.5 Haiku', 'claude-3-5-haiku-20241022'),
  ('Claude 3 Opus', 'claude-3-opus-20240229'),
];
