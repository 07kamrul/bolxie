import 'package:material_ui/material_ui.dart';

/// Spacing scale (logical px).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadii {
  static const double button = 18;
  static const double card = 20;
  static const double chip = 14;
}

/// Brand colors shared by every screen and the HUD.
abstract final class AppColors {
  static const Color pink = Color(0xFFFF5C8A);
  static const Color orange = Color(0xFFFFB84D);
  static const Color blue = Color(0xFF4DB8FF);
  static const Color gold = Color(0xFFFFD43B);
  static const Color danger = Color(0xFFFF4D4D);
  static const LinearGradient brand = LinearGradient(
    colors: [pink, orange, blue],
  );
}

abstract final class AppTypography {
  static const String fontFamily = 'Fredoka';
  static const double titleLarge = 64;
  static const double titleCompact = 44;
  static const double score = 38;
  static const double scoreCompact = 28;
  static const double caption = 12;
}

abstract final class AppDurations {
  static const Duration tap = Duration(milliseconds: 90);
  static const Duration page = Duration(milliseconds: 260);
  static const Duration fast = Duration(milliseconds: 150);
}
