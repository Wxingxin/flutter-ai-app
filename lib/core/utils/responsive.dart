import 'package:flutter/material.dart';

enum ScreenSize { mobile, tablet, desktop }

class Responsive {
  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1100) return ScreenSize.desktop;
    if (width >= 650) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  static bool isMobile(BuildContext context) => of(context) == ScreenSize.mobile;
  static bool isTablet(BuildContext context) => of(context) == ScreenSize.tablet;
  static bool isDesktop(BuildContext context) => of(context) == ScreenSize.desktop;
  static bool isWide(BuildContext context) => of(context) != ScreenSize.mobile;

  /// 宽屏时返回固定宽度容器，移动端返回全宽
  static double contentMaxWidth(BuildContext context) {
    return switch (of(context)) {
      ScreenSize.desktop => 860.0,
      ScreenSize.tablet => 640.0,
      ScreenSize.mobile => double.infinity,
    };
  }

  /// 响应式水平 padding
  static EdgeInsets pagePadding(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1100) return EdgeInsets.symmetric(horizontal: (w - 860) / 2);
    if (w >= 650) return const EdgeInsets.symmetric(horizontal: 32);
    return const EdgeInsets.symmetric(horizontal: 0);
  }
}
