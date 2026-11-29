import 'package:flutter/widgets.dart';

/// Coarse screen classes used for layout decisions.
enum ScreenClass { compact, medium, expanded }

/// Single source of truth for responsive decisions in the Flutter layer.
abstract final class Breakpoints {
  static const double wideAspect = 1.15;
  static const double compactHeight = 560;
  static const double compactWidth = 360;
  static const double mediumWidth = 600;
  static const double expandedWidth = 900;

  /// Range of text scaling honoured on game screens; beyond it layouts break.
  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.3;

  static bool isWide(Size s) => s.height > 0 && s.width / s.height > wideAspect;
  static bool isCompactHeight(Size s) => s.height < compactHeight;
  static bool isCompactWidth(Size s) => s.width < compactWidth;

  /// Classifies by the short side so a landscape phone stays compact.
  static ScreenClass classify(Size s) {
    final shortSide = s.width < s.height ? s.width : s.height;
    if (shortSide < mediumWidth) return ScreenClass.compact;
    return s.width >= expandedWidth ? ScreenClass.expanded : ScreenClass.medium;
  }
}
