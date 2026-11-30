import 'package:bloxie/core/theme/app_tokens.dart';
import 'package:bloxie/game/levels/level_spec.dart';
import 'package:material_ui/material_ui.dart';

/// Icons, colors and copy shared by every level surface (map, HUD, cards).
abstract final class LevelGoalStyle {
  static IconData icon(LevelGoalType type) => switch (type) {
    LevelGoalType.reachScore => Icons.emoji_events_rounded,
    LevelGoalType.clearLines => Icons.view_stream_rounded,
    LevelGoalType.clearBlockers => Icons.landscape_rounded,
    LevelGoalType.clearColor => Icons.palette_rounded,
  };

  static Color color(LevelGoalType type) => switch (type) {
    LevelGoalType.reachScore => AppColors.gold,
    LevelGoalType.clearLines => AppColors.blue,
    LevelGoalType.clearBlockers => const Color(0xFFB0B8C4),
    LevelGoalType.clearColor => AppColors.orange,
  };

  /// One-line explanation shown the first time a goal type appears.
  static String tip(LevelGoalType type) => switch (type) {
    LevelGoalType.reachScore =>
      'Reach the target score. Clearing several lines at once scores big!',
    LevelGoalType.clearLines =>
      'Fill whole rows or columns to clear them. Every line counts.',
    LevelGoalType.clearBlockers =>
      'Stones can only be removed by clearing the line they sit on.',
    LevelGoalType.clearColor =>
      'Only blocks of the goal color count. Clear lines that hold them.',
  };

  static String failReason(LevelFailReason? reason) => switch (reason) {
    LevelFailReason.outOfMoves => 'Out of moves',
    LevelFailReason.noSpace => 'No space left',
    null => 'Level failed',
  };
}
