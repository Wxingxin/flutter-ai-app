import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../utils/responsive.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _selectedIndex(String location) {
    if (location.startsWith(AppRoutes.voice)) return 1;
    if (location.startsWith(AppRoutes.tasks)) return 2;
    if (location.startsWith(AppRoutes.settings)) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0: context.go(AppRoutes.chat);
      case 1: context.go(AppRoutes.voice);
      case 2: context.go(AppRoutes.tasks);
      case 3: context.go(AppRoutes.settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _selectedIndex(location);

    if (Responsive.isWide(context)) {
      return _WideLayout(
        selectedIndex: index,
        onTap: (i) => _onTap(context, i),
        child: child,
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => _onTap(context, i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: '对话'),
          NavigationDestination(icon: Icon(Icons.mic_none), selectedIcon: Icon(Icons.mic), label: '语音'),
          NavigationDestination(icon: Icon(Icons.check_circle_outline), selectedIcon: Icon(Icons.check_circle), label: '日程'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: '设置'),
        ],
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final Widget child;

  const _WideLayout({required this.selectedIndex, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      body: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.4))),
            ),
            child: NavigationRail(
              extended: isDesktop,
              selectedIndex: selectedIndex,
              onDestinationSelected: onTap,
              minWidth: 72,
              minExtendedWidth: 200,
              labelType: isDesktop ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              leading: Padding(
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: isDesktop ? 12 : 0),
                child: isDesktop
                    ? Row(children: [
                        _Logo(colorScheme: colorScheme),
                        const SizedBox(width: 12),
                        Text('私人助手', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colorScheme.onSurface)),
                      ])
                    : _Logo(colorScheme: colorScheme),
              ),
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: Text('对话')),
                NavigationRailDestination(icon: Icon(Icons.mic_none), selectedIcon: Icon(Icons.mic), label: Text('语音')),
                NavigationRailDestination(icon: Icon(Icons.check_circle_outline), selectedIcon: Icon(Icons.check_circle), label: Text('日程')),
                NavigationRailDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: Text('设置')),
              ],
            ),
          ),
          Expanded(
            child: isDesktop
                ? Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 860), child: child))
                : child,
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final ColorScheme colorScheme;
  const _Logo({required this.colorScheme});

  @override
  Widget build(BuildContext context) => Container(
    width: 36, height: 36,
    decoration: BoxDecoration(color: colorScheme.primary, borderRadius: BorderRadius.circular(10)),
    child: const Icon(Icons.auto_awesome, size: 20, color: Colors.white),
  );
}
