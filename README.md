# 私人 AI 助手 App

Flutter 跨平台私人助手，支持 Android 和 Web，集成 AI 对话、语音交互、日程任务管理。

## 快速开始

### 1. 安装依赖
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### 2. 运行
```bash
flutter run                    # Android
flutter run -d chrome          # Web 开发
flutter build web --release    # Web 生产构建
```

### 3. 配置 API Key
进入 App → 设置 → API Key，输入 Anthropic API Key（sk-ant-...）

---

## Web 部署（CORS 代理）

浏览器不允许前端直接携带自定义 Header 请求第三方 API，需部署代理服务器：

```bash
cd proxy && npm install && npm start
```

部署到 Railway / Render / Fly.io 后，将地址填入：
lib/features/chat/data/services/claude_api_service.dart
→ static const String _webProxyBase = 'https://your-proxy.example.com';

---

## Android 发布
```bash
flutter build apk --release         # APK
flutter build appbundle --release   # Google Play AAB
```

---

## 开发路线图

| 阶段 | 功能 | 状态 |
|------|------|------|
| 阶段 1 | 项目初始化 + 路由 + 主题 | ✅ |
| 阶段 2 | AI 对话（流式输出 + 历史持久化） | ✅ |
| 阶段 3 | 语音交互（STT + TTS） | ✅ |
| 阶段 4 | 日程任务管理 + 本地通知 | ✅ |
| 阶段 6 | 响应式布局 + 引导页 + Web 适配 | ✅ |

## 技术栈
- 状态管理：flutter_riverpod 2.x
- 路由：go_router（ShellRoute + onboarding redirect）
- AI：Claude API via Dio（SSE 流式）
- 语音：speech_to_text（STT）+ flutter_tts（TTS）
- 存储：Hive + SharedPreferences
- 通知：flutter_local_notifications
