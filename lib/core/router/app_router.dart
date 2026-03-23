import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/voice/presentation/pages/voice_page.dart';
import '../../features/tasks/presentation/pages/tasks_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../shell/main_shell.dart';
import '../pages/onboarding_page.dart';

part 'app_router.g.dart';

abstract class AppRoutes {
  static const onboarding = '/onboarding';
  static const chat = '/chat';
  static const voice = '/voice';
  static const tasks = '/tasks';
  static const settings = '/settings';
}

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: AppRoutes.chat,
    debugLogDiagnostics: false,
    redirect: (context, state) async {
      // 首次启动跳转引导页
      final prefs = await SharedPreferences.getInstance();
      final done = prefs.getBool('onboarding_done') ?? false;
      if (!done && state.matchedLocation != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.chat,
            pageBuilder: (context, state) => const NoTransitionPage(child: ChatPage()),
          ),
          GoRoute(
            path: AppRoutes.voice,
            pageBuilder: (context, state) => const NoTransitionPage(child: VoicePage()),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            pageBuilder: (context, state) => const NoTransitionPage(child: TasksPage()),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(child: SettingsPage()),
          ),
        ],
      ),
    ],
  );
}
