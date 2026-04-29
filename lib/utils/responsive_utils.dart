import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Screen size breakpoints
enum ScreenSize { mobile, tablet, desktop }

/// Responsive layout utilities for cross-platform sizing
class ResponsiveUtils {
  static ScreenSize getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return ScreenSize.mobile;
    if (width < 1024) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  static bool get isWeb => kIsWeb;

  static bool get isMobile {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  static bool get isDesktop {
    if (kIsWeb) return true; // treat web as desktop-like
    try {
      return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    } catch (_) {
      return false;
    }
  }

  /// Dynamic font scale based on screen width
  static double fontScale(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 0.8;
    if (width < 600) return 1.0;
    if (width < 1024) return 1.15;
    return 1.3;
  }

  /// Adaptive padding
  static EdgeInsets screenPadding(BuildContext context) {
    switch (getScreenSize(context)) {
      case ScreenSize.mobile:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
      case ScreenSize.tablet:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 20);
      case ScreenSize.desktop:
        return const EdgeInsets.symmetric(horizontal: 64, vertical: 24);
    }
  }

  /// Grid column count for level cards
  static int gridColumns(BuildContext context) {
    switch (getScreenSize(context)) {
      case ScreenSize.mobile:
        return 1;
      case ScreenSize.tablet:
        return 2;
      case ScreenSize.desktop:
        return 3;
    }
  }

  /// Max content width
  static double maxContentWidth(BuildContext context) {
    switch (getScreenSize(context)) {
      case ScreenSize.mobile:
        return double.infinity;
      case ScreenSize.tablet:
        return 700;
      case ScreenSize.desktop:
        return 1000;
    }
  }

  /// Game camera resolution based on screen
  static Size cameraResolution(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return const Size(400, 280);
      case ScreenSize.tablet:
        return const Size(480, 300);
      case ScreenSize.desktop:
        return const Size(520, 320);
    }
  }
}
